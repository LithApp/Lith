// Lith
// Copyright (C) 2020 Martin Bříza
// Copyright (C) 2020 Václav Kubernát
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

#include "uploader.h"

#include <QAbstractEventDispatcher>
#include <QApplication>
#include <QBuffer>
#include <QDateTime>
#include <QFile>
#include <QFileInfo>
#include <QHttpMultiPart>
#include <QImageReader>
#include <QJsonDocument>
#include <QJsonObject>
#include <QMimeDatabase>
#include <QNetworkAccessManager>
#include <QRandomGenerator>
#include <QUrl>

#include "ftpclient.h"
#include "lith.h"

QString UploadBackend::generateFilename(const QString& suffix) {
    // random name so the files can't be guessed and don't overwrite each other
    auto name = QStringLiteral("%1-%2")
                    .arg(QDateTime::currentDateTime().toString(QStringLiteral("yyyyMMdd-hhmmss")))
                    .arg(QRandomGenerator::global()->generate(), 8, 16, QLatin1Char('0'));
    if (!suffix.isEmpty()) {
        name += QLatin1Char('.') + suffix;
    }
    return name;
}

QString UploadBackend::joinBaseUrl(const QString& base, const QString& encodedName) {
    auto normalized = base.trimmed();
    if (!normalized.endsWith(QLatin1Char('/'))) {
        normalized += QLatin1Char('/');
    }
    return normalized + encodedName;
}

void ImgurUploadBackend::upload(const QByteArray& data, const QString& suffix) {
    // Build authenticated multipart/form-data request for Imgur
    auto* mgr = new QNetworkAccessManager(this);
    QNetworkRequest request(QUrl(QStringLiteral("https://api.imgur.com/3/image")));
    request.setRawHeader(
        QByteArrayLiteral("Authorization"), QByteArrayLiteral("Client-ID ") + Lith::settingsGet()->imgurApiKeyGet().toUtf8()
    );

    const auto name = generateFilename(suffix.isEmpty() ? QStringLiteral("png") : suffix);
    const auto mimeType = QMimeDatabase().mimeTypeForFileNameAndData(name, data).name();
    auto* multiPart = new QHttpMultiPart(QHttpMultiPart::FormDataType);
    QHttpPart imagePart;
    imagePart.setHeader(QNetworkRequest::ContentTypeHeader, mimeType);
    imagePart.setHeader(QNetworkRequest::ContentDispositionHeader, QStringLiteral("form-data; name=\"image\"; filename=\"%1\"").arg(name));
    imagePart.setBody(data);
    multiPart->append(imagePart);

    // Send upload and parse response / error reason
    auto* reply = mgr->post(request, multiPart);
    multiPart->setParent(reply);
    connect(reply, &QNetworkReply::finished, this, [this, mgr, reply]() {
        const auto body = reply->readAll();
        const auto doc = QJsonDocument::fromJson(body);
        if (doc.isObject() && doc[QStringLiteral("success")].toBool()) {
            emit success(doc[QStringLiteral("data")][QStringLiteral("link")].toString());
        } else {
            // Map HTTP 429 first, then try JSON error fields, Qt error string, and HTTP status/body
            const int statusCode = reply->attribute(QNetworkRequest::HttpStatusCodeAttribute).toInt();
            QString message;
            if (statusCode == 429) {
                message = QStringLiteral("Too many requests — the server is rate limiting uploads, please wait a moment and try again");
            }
            if (message.isEmpty() && doc.isObject()) {
                const auto errVal = doc[QStringLiteral("data")][QStringLiteral("error")];
                if (errVal.isString()) {
                    message = errVal.toString();
                } else if (errVal.isObject()) {
                    message = errVal.toObject().value(QStringLiteral("message")).toString();
                }
            }
            if (message.isEmpty() && reply->error() != QNetworkReply::NoError) {
                message = reply->errorString();
            }
            if (message.isEmpty()) {
                const auto trimmedBody = QString::fromUtf8(body).trimmed().left(200);
                if (statusCode != 0 && !trimmedBody.isEmpty()) {
                    message = QStringLiteral("HTTP %1: %2").arg(statusCode).arg(trimmedBody);
                } else if (statusCode != 0) {
                    message = QStringLiteral("HTTP %1").arg(statusCode);
                } else if (!trimmedBody.isEmpty()) {
                    message = trimmedBody;
                } else {
                    message = QStringLiteral("Unknown error");
                }
            }
            emit error(message);
        }
        reply->deleteLater();
        mgr->deleteLater();
    });
}

void FtpUploadBackend::upload(const QByteArray& data, const QString& suffix) {
    auto* settings = Lith::settingsGet();

    // Validate public base URL used to build the final link
    const auto publicUrl = settings->ftpPublicUrlGet().trimmed();
    if (publicUrl.isEmpty() || !QUrl(publicUrl).isValid()) {
        emit error(QStringLiteral("The public URL of the FTP server is not set"));
        return;
    }

    // Collect FTP/FTPS connection configuration and target filename
    FtpConfig config;
    config.host = settings->ftpHostGet().trimmed();
    config.port = static_cast<quint16>(settings->ftpPortGet());
    config.security = settings->ftpSecurityGet() == 0 ? FtpConfig::Security::None : FtpConfig::Security::ExplicitTls;
    config.allowSelfSignedCertificates = settings->ftpAllowSelfSignedCertificatesGet();
    config.username = settings->ftpUsernameGet();
    config.directory = settings->ftpDirectoryGet().trimmed();

    const auto name = generateFilename(suffix);
    const auto resultUrl = joinBaseUrl(publicUrl, QString::fromLatin1(QUrl::toPercentEncoding(name)));

    // Fetch password from keychain and perform async upload
    auto* client = new FtpClient(this);
    [](FtpUploadBackend* self, FtpClient* client, FtpConfig config, QString name, QByteArray data, QString resultUrl) -> QCoro::Task<> {
        config.password = (co_await Lith::settingsGet()->ftpPasswordGet()).value_or(QString());
        const auto result = co_await client->upload(config, name, data);
        client->deleteLater();
        if (result.isEmpty()) {
            emit self->success(resultUrl);
        } else {
            emit self->error(result);
        }
    }(this, client, config, name, data, resultUrl);
}

void HttpUploadBackend::upload(const QByteArray& data, const QString& suffix) {
    auto* settings = Lith::settingsGet();

    // Validate target URL and resolve PUT filename suffix if trailing slash
    const auto rawUrl = settings->httpUploadUrlGet().trimmed();
    QUrl targetUrl(rawUrl);
    if (rawUrl.isEmpty() || !targetUrl.isValid() ||
        (targetUrl.scheme() != QStringLiteral("http") && targetUrl.scheme() != QStringLiteral("https"))) {
        emit error(QStringLiteral("The HTTP upload URL is not a valid http/https URL"));
        return;
    }

    const auto name = generateFilename(suffix);
    const auto encodedName = QString::fromLatin1(QUrl::toPercentEncoding(name));
    const bool isPost = settings->httpUploadMethodGet() == 1;
    const auto fieldName = settings->httpUploadFieldNameGet().trimmed();

    if (!isPost && targetUrl.path().endsWith(QLatin1Char('/'))) {
        targetUrl.setPath(targetUrl.path() + encodedName);
    }

    // Dispatch as multipart POST, raw POST, or raw PUT
    const auto mimeType = QMimeDatabase().mimeTypeForFileNameAndData(name, data).name();
    auto* mgr = new QNetworkAccessManager(this);
    QNetworkRequest request(targetUrl);

    QNetworkReply* reply = nullptr;
    if (isPost && !fieldName.isEmpty()) {
        auto* multiPart = new QHttpMultiPart(QHttpMultiPart::FormDataType);
        QHttpPart filePart;
        filePart.setHeader(QNetworkRequest::ContentTypeHeader, mimeType);
        filePart.setHeader(
            QNetworkRequest::ContentDispositionHeader, QStringLiteral("form-data; name=\"%1\"; filename=\"%2\"").arg(fieldName, name)
        );
        filePart.setBody(data);
        multiPart->append(filePart);
        reply = mgr->post(request, multiPart);
        multiPart->setParent(reply);
    } else if (isPost) {
        request.setHeader(QNetworkRequest::ContentTypeHeader, mimeType);
        reply = mgr->post(request, data);
    } else {
        request.setHeader(QNetworkRequest::ContentTypeHeader, mimeType);
        reply = mgr->put(request, data);
    }

    // Handle reply errors and extract the uploaded file URL
    const auto publicUrl = settings->httpUploadPublicUrlGet().trimmed();
    connect(reply, &QNetworkReply::finished, this, [this, mgr, reply, isPost, targetUrl, publicUrl, encodedName]() {
        const int statusCode = reply->attribute(QNetworkRequest::HttpStatusCodeAttribute).toInt();
        const auto body = reply->readAll();
        if (reply->error() != QNetworkReply::NoError || (statusCode != 0 && (statusCode < 200 || statusCode >= 300))) {
            if (statusCode == 429) {
                emit error(QStringLiteral("Too many requests — the server is rate limiting uploads, please wait a moment and try again"));
            } else {
                emit error(
                    reply->error() != QNetworkReply::NoError ? reply->errorString()
                                                             : QStringLiteral("HTTP upload failed with status %1").arg(statusCode)
                );
            }
            reply->deleteLater();
            mgr->deleteLater();
            return;
        }

        // Try plain-text URL, Location header, JSON url/link fields, fallback base URL, then PUT URL
        QString resultUrl;
        const auto textBody = QString::fromUtf8(body).trimmed();
        if (textBody.startsWith(QStringLiteral("http://")) || textBody.startsWith(QStringLiteral("https://"))) {
            const auto firstLine = textBody.section(QLatin1Char('\n'), 0, 0).trimmed();
            if (QUrl(firstLine).isValid()) {
                resultUrl = firstLine;
            }
        }
        if (resultUrl.isEmpty()) {
            const auto location = reply->header(QNetworkRequest::LocationHeader).toUrl();
            if (location.isValid() && !location.isEmpty()) {
                resultUrl = targetUrl.resolved(location).toString();
            }
        }
        if (resultUrl.isEmpty()) {
            const auto doc = QJsonDocument::fromJson(body);
            if (doc.isObject()) {
                const auto obj = doc.object();
                for (const auto& candidate :
                     {obj[QStringLiteral("url")].toString(), obj[QStringLiteral("link")].toString(),
                      obj[QStringLiteral("data")][QStringLiteral("link")].toString()}) {
                    if (!candidate.isEmpty()) {
                        resultUrl = candidate;
                        break;
                    }
                }
            }
        }
        if (resultUrl.isEmpty() && !publicUrl.isEmpty()) {
            resultUrl = joinBaseUrl(publicUrl, encodedName);
        }
        if (resultUrl.isEmpty() && !isPost) {
            resultUrl = targetUrl.toString();
        }

        if (!resultUrl.isEmpty()) {
            emit success(resultUrl);
        } else {
            emit error(QStringLiteral("HTTP upload succeeded, but the server did not return a file URL"));
        }
        reply->deleteLater();
        mgr->deleteLater();
    });
}

Uploader::Uploader(QObject* parent)
    : QObject(parent) {
}

UploadBackend* Uploader::createBackend() {
    const auto backend = Lith::settingsGet()->uploaderBackendGet();
    if (backend == QStringLiteral("ftp")) {
        return new FtpUploadBackend(this);
    }
    if (backend == QStringLiteral("http")) {
        return new HttpUploadBackend(this);
    }
    return new ImgurUploadBackend(this);
}

void Uploader::dispatch(const QByteArray& data, const QString& suffix) {
    auto* backend = createBackend();
    workingSet(true);
    connect(backend, &UploadBackend::success, this, [this, backend](const QString& url) {
        workingSet(false);
        emit success(url);
        backend->deleteLater();
    });
    connect(backend, &UploadBackend::error, this, [this, backend](const QString& message) {
        workingSet(false);
        emit error(message);
        backend->deleteLater();
    });
    backend->upload(data, suffix);
}

void Uploader::upload(const QString& path) {
    qApp->eventDispatcher()->processEvents(QEventLoop::AllEvents);

    QFile* file = nullptr;
    if (path.startsWith(QStringLiteral("file://"))) {
        file = new QFile(QUrl(path).toLocalFile());
    } else if (path.startsWith(QStringLiteral("file:assets-library"))) {
        QImageIOHandler::Transformations transformation;
        {
            // this needs to be in its own scope
            // because if it exists when I try to open the image, the whole thing freezes
            QImageReader imR(QUrl(path).toLocalFile());
            transformation = imR.transformation();
        }
        QImage im(QUrl(path).toLocalFile());
        if (transformation == QImageIOHandler::TransformationRotate90) {
            QTransform transform;
            transform.translate(im.size().width() / 2.0, im.size().height() / 2.0);
            transform.rotate(90);
            im = im.transformed(transform);
        } else if (transformation == QImageIOHandler::TransformationRotate180) {
            QTransform transform;
            transform.translate(im.size().width() / 2.0, im.size().height() / 2.0);
            transform.rotate(180);
            im = im.transformed(transform);
        } else if (transformation == QImageIOHandler::TransformationRotate270) {
            QTransform transform;
            transform.translate(im.size().width() / 2.0, im.size().height() / 2.0);
            transform.rotate(270);
            im = im.transformed(transform);
        }
        uploadBinary(im);
        return;
    } else {
        file = new QFile(path);
    }
    if (!file->open(QIODevice::ReadOnly)) {
        emit error(QStringLiteral("Could not open file %1").arg(path));
        file->deleteLater();
        return;
    }

    const auto suffix = QFileInfo(file->fileName()).suffix().toLower();
    const auto bytes = file->readAll();
    file->deleteLater();
    dispatch(bytes, suffix);
}

void Uploader::uploadBinary(QImage data) {
    if (Lith::settingsGet()->uploaderBackendGet() == QStringLiteral("imgur") && data.size().width() > 2500) {
        data = data.scaled(data.size() / 2.0);
    }
    QByteArray arr;
    QBuffer buffer(&arr);
    buffer.open(QIODevice::WriteOnly);
    data.save(&buffer, "PNG");
    buffer.close();
    dispatch(arr, QStringLiteral("png"));
}
