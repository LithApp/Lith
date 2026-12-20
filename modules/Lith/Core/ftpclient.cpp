// Lith
// Copyright (C) 2020 Martin Bříza
//
// This program is free software; you can redistribute it and/or
// modify it under the terms of the GNU General Public License
// as published by the Free Software Foundation; either version 2
// of the License, or (at your option) any later version.
//
// This program is distributed in the hope that it will be useful,
// but WITHOUT ANY WARRANTY; without even the implied warranty of
// MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
// GNU General Public License for more details.
//
// You should have received a copy of the GNU General Public License
// along with this program; If not, see <http://www.gnu.org/licenses/>.

#include "ftpclient.h"

#include <QCoro/QCoroSignal>
#include <QRegularExpression>
#include <chrono>

using namespace std::chrono_literals;

namespace {
constexpr auto kTimeout = 15000ms;

bool hasLineBreak(const QString& s) {
    return s.contains(QLatin1Char('\r')) || s.contains(QLatin1Char('\n'));
}
}  // namespace

FtpClient::FtpClient(QObject* parent)
    : QObject(parent) {
}

#ifdef __EMSCRIPTEN__
QCoro::Task<QString> FtpClient::upload(const FtpConfig& config, const QString& remoteName, const QByteArray& data) {
    Q_UNUSED(config)
    Q_UNUSED(remoteName)
    Q_UNUSED(data)
    co_return QStringLiteral("FTP upload is not supported in WebAssembly builds");
}
#else
void FtpClient::watch(QSslSocket* socket) {
    connect(socket, &QAbstractSocket::errorOccurred, this, [this, socket]() {
        if (m_error.isEmpty()) {
            m_error = socket->errorString();
        }
        emit activity();
    });
    connect(socket, &QSslSocket::sslErrors, this, [this, socket](const QList<QSslError>& errors) {
        if (m_allowSelfSigned) {
            socket->ignoreSslErrors();
            return;
        }
        if (m_error.isEmpty() && !errors.isEmpty()) {
            m_error = errors.first().errorString();
        }
        emit activity();
    });
    connect(socket, &QIODevice::readyRead, this, &FtpClient::activity);
    connect(socket, &QIODevice::bytesWritten, this, &FtpClient::activity);
    connect(socket, &QAbstractSocket::stateChanged, this, &FtpClient::activity);
    connect(socket, &QSslSocket::encrypted, this, &FtpClient::activity);
}

QCoro::Task<bool> FtpClient::waitFor(const std::function<bool()>& done) {
    while (true) {
        if (!m_error.isEmpty()) {
            co_return false;
        }
        if (done()) {
            co_return true;
        }
        auto result = co_await qCoro(this, &FtpClient::activity, kTimeout);
        if (!result.has_value()) {
            if (m_error.isEmpty()) {
                m_error = QStringLiteral("Connection timed out");
            }
            co_return false;
        }
    }
}

QCoro::Task<bool> FtpClient::readReply(Reply& reply) {
    reply = {};
    int multilineCode = 0;
    while (true) {
        const bool ready = co_await waitFor([this] {
            return m_control->canReadLine() || m_control->state() == QAbstractSocket::UnconnectedState;
        });
        if (!ready) {
            co_return false;
        }
        if (!m_control->canReadLine()) {
            m_error = QStringLiteral("Connection closed by the server");
            co_return false;
        }
        const QString line = QString::fromUtf8(m_control->readLine()).trimmed();
        static const QRegularExpression re(QStringLiteral("^(\\d{3})([ -])?(.*)$"));
        const auto match = re.match(line);
        if (!match.hasMatch()) {
            reply.text += line + QLatin1Char('\n');
            continue;
        }
        const int code = match.captured(1).toInt();
        const bool dash = match.captured(2) == QStringLiteral("-");
        reply.text += match.captured(3) + QLatin1Char('\n');
        if (multilineCode == 0) {
            reply.code = code;
            if (dash) {
                multilineCode = code;
                continue;
            }
            co_return true;
        }
        if (code == multilineCode && !dash) {
            co_return true;
        }
    }
}

QCoro::Task<bool> FtpClient::command(const QString& line, Reply& reply) {
    m_control->write(line.toUtf8() + "\r\n");
    co_return co_await readReply(reply);
}

QCoro::Task<bool> FtpClient::changeDirectory(const QString& directory) {
    Reply reply;
    if (directory.startsWith(QLatin1Char('/'))) {
        if (!co_await command(QStringLiteral("CWD /"), reply)) {
            co_return false;
        }
    }
    const auto segments = directory.split(QLatin1Char('/'), Qt::SkipEmptyParts);
    for (const auto& segment : segments) {
        if (!co_await command(QStringLiteral("CWD ") + segment, reply)) {
            co_return false;
        }
        if (reply.code / 100 == 2) {
            continue;
        }
        if (!co_await command(QStringLiteral("MKD ") + segment, reply)) {
            co_return false;
        }
        if (reply.code / 100 != 2) {
            m_error = QStringLiteral("Could not create directory %1: %2").arg(segment, reply.text.trimmed());
            co_return false;
        }
        if (!co_await command(QStringLiteral("CWD ") + segment, reply)) {
            co_return false;
        }
        if (reply.code / 100 != 2) {
            m_error = QStringLiteral("Could not enter directory %1: %2").arg(segment, reply.text.trimmed());
            co_return false;
        }
    }
    co_return true;
}

QCoro::Task<bool> FtpClient::openDataConnection(QSslSocket*& data) {
    Reply reply;
    quint16 port = 0;

    if (!co_await command(QStringLiteral("EPSV"), reply)) {
        co_return false;
    }
    if (reply.code == 229) {
        static const QRegularExpression re(QStringLiteral("\\(\\|\\|\\|(\\d+)\\|\\)"));
        const auto match = re.match(reply.text);
        if (match.hasMatch()) {
            port = match.captured(1).toUShort();
        }
    }
    if (port == 0) {
        if (!co_await command(QStringLiteral("PASV"), reply)) {
            co_return false;
        }
        static const QRegularExpression re(QStringLiteral("(\\d+),(\\d+),(\\d+),(\\d+),(\\d+),(\\d+)"));
        const auto match = re.match(reply.text);
        if (reply.code != 227 || !match.hasMatch()) {
            m_error = QStringLiteral("Server does not support passive mode: %1").arg(reply.text.trimmed());
            co_return false;
        }
        port = static_cast<quint16>(match.captured(5).toInt() * 256 + match.captured(6).toInt());
    }

    data = new QSslSocket(this);
    watch(data);
    // The address announced by PASV is ignored on purpose, it is often a private one behind NAT.
    data->connectToHost(m_host, port);
    co_return co_await waitFor([data] { return data->state() == QAbstractSocket::ConnectedState; });
}

QCoro::Task<QString> FtpClient::upload(const FtpConfig& config, const QString& remoteName, const QByteArray& data) {
    m_error.clear();
    QString error = co_await run(config, remoteName, data);
    if (m_control) {
        m_control->abort();
    }
    co_return error;
}

/*
 * Executes a complete FTP upload transaction on the control connection.
 *
 * Workflow summary:
 * 1) Validate user-provided settings and reject unsafe values early.
 * 2) Initialize control socket state (including optional explicit TLS mode).
 * 3) Negotiate login/session parameters and switch to target directory.
 * 4) Open a passive data connection and transfer the payload.
 * 5) Collect server replies and return an error message on failure.
 *
 * Error handling:
 * - On any failure, `m_error` is populated with a user-facing message and returned.
 * - On success, an empty string is returned.
 */
QCoro::Task<QString> FtpClient::run(const FtpConfig& config, const QString& remoteName, const QByteArray& payload) {
    const bool useTls = config.security == FtpConfig::Security::ExplicitTls;
    if (config.host.isEmpty()) {
        m_error = QStringLiteral("FTP host is not set");
        co_return m_error;
    }
    if (hasLineBreak(config.username) || hasLineBreak(config.password) || hasLineBreak(config.directory) || hasLineBreak(remoteName)) {
        m_error = QStringLiteral("Invalid characters in FTP settings");
        co_return m_error;
    }
    if (useTls && !QSslSocket::supportsSsl()) {
        m_error = QStringLiteral("TLS is not available in this build");
        co_return m_error;
    }

    m_host = config.host;
    m_allowSelfSigned = config.allowSelfSignedCertificates;
    m_control = new QSslSocket(this);
    watch(m_control);
    m_control->connectToHost(config.host, config.port);
    if (!co_await waitFor([this] { return m_control->state() == QAbstractSocket::ConnectedState; })) {
        co_return m_error;
    }

    Reply reply;
    if (!co_await readReply(reply)) {
        co_return m_error;
    }
    if (reply.code != 220) {
        m_error = QStringLiteral("Unexpected greeting: %1").arg(reply.text.trimmed());
        co_return m_error;
    }

    if (useTls) {
        if (!co_await command(QStringLiteral("AUTH TLS"), reply)) {
            co_return m_error;
        }
        if (reply.code != 234) {
            m_error = QStringLiteral("Server does not support FTPS: %1").arg(reply.text.trimmed());
            co_return m_error;
        }
        m_control->startClientEncryption();
        if (!co_await waitFor([this] { return m_control->isEncrypted(); })) {
            co_return m_error;
        }
        if (!co_await command(QStringLiteral("PBSZ 0"), reply) || !co_await command(QStringLiteral("PROT P"), reply)) {
            co_return m_error;
        }
        if (reply.code / 100 != 2) {
            m_error = QStringLiteral("Could not enable data channel encryption: %1").arg(reply.text.trimmed());
            co_return m_error;
        }
    }

    if (!co_await command(QStringLiteral("USER ") + config.username, reply)) {
        co_return m_error;
    }
    if (reply.code == 331 || reply.code == 332) {
        if (!co_await command(QStringLiteral("PASS ") + config.password, reply)) {
            co_return m_error;
        }
    }
    if (reply.code != 230) {
        m_error = QStringLiteral("Login failed: %1").arg(reply.text.trimmed());
        co_return m_error;
    }

    if (!co_await command(QStringLiteral("TYPE I"), reply)) {
        co_return m_error;
    }
    if (!co_await changeDirectory(config.directory)) {
        co_return m_error;
    }

    QSslSocket* dataSocket = nullptr;
    if (!co_await openDataConnection(dataSocket)) {
        co_return m_error;
    }

    if (!co_await command(QStringLiteral("STOR ") + remoteName, reply)) {
        co_return m_error;
    }
    if (reply.code / 100 != 1) {
        m_error = QStringLiteral("Server refused the upload: %1").arg(reply.text.trimmed());
        co_return m_error;
    }

    if (useTls) {
        dataSocket->startClientEncryption();
        if (!co_await waitFor([dataSocket] { return dataSocket->isEncrypted(); })) {
            co_return m_error;
        }
    }
    dataSocket->write(payload);
    // Closing right after bytesToWrite() hits zero can drop data still queued in the TLS layer,
    // so wait until the socket stays quiet for a moment.
    if (!co_await waitFor([dataSocket] { return dataSocket->bytesToWrite() == 0; })) {
        co_return m_error;
    }
    if (useTls) {
        connect(dataSocket, &QSslSocket::encryptedBytesWritten, this, &FtpClient::activity);
        while (co_await qCoro(this, &FtpClient::activity, 300ms)) {
            if (!m_error.isEmpty()) {
                co_return m_error;
            }
        }
    }
    dataSocket->disconnectFromHost();
    if (!co_await waitFor([dataSocket] { return dataSocket->state() == QAbstractSocket::UnconnectedState; })) {
        co_return m_error;
    }

    if (!co_await readReply(reply)) {
        co_return m_error;
    }
    if (reply.code / 100 != 2) {
        m_error = QStringLiteral("Upload failed: %1").arg(reply.text.trimmed());
        co_return m_error;
    }

    co_return QString();
}
#endif  // __EMSCRIPTEN__
