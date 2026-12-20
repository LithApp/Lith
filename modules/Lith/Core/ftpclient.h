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

#ifndef FTPCLIENT_H
#define FTPCLIENT_H

#include <QByteArray>
#include <functional>
#include <QObject>
#include <QString>
#ifndef __EMSCRIPTEN__
  #include <QSslSocket>
#endif  // __EMSCRIPTEN__
#include <QCoro/QCoroTask>

struct FtpConfig {
    enum class Security {
        None,
        ExplicitTls,  // AUTH TLS (FTPES)
    };

    QString host;
    quint16 port = 21;
    Security security = Security::ExplicitTls;
    QString username;
    QString password;
    QString directory;
    bool allowSelfSignedCertificates = false;
};

// Minimal single-shot FTP/FTPES client: connects, logs in, changes (and creates) a
// directory and stores a single file using passive mode.
class FtpClient : public QObject {
    Q_OBJECT
public:
    explicit FtpClient(QObject* parent = nullptr);

    // Returns an empty string on success, an error message otherwise.
    QCoro::Task<QString> upload(const FtpConfig& config, const QString& remoteName, const QByteArray& data);

signals:
    void activity();

private:
    struct Reply {
        int code = 0;
        QString text;
    };

#ifndef __EMSCRIPTEN__
    void watch(QSslSocket* socket);
    QCoro::Task<bool> waitFor(const std::function<bool()>& done);
    QCoro::Task<bool> readReply(Reply& reply);
    QCoro::Task<bool> command(const QString& line, Reply& reply);
    QCoro::Task<bool> openDataConnection(QSslSocket*& data);
    QCoro::Task<bool> changeDirectory(const QString& directory);
    QCoro::Task<QString> run(const FtpConfig& config, const QString& remoteName, const QByteArray& data);

    QSslSocket* m_control = nullptr;
    QString m_host;
    bool m_allowSelfSigned = false;
    QString m_error;
#endif  // __EMSCRIPTEN__
};

#endif  // FTPCLIENT_H
