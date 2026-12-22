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

#ifndef UPLOADER_H
#define UPLOADER_H

#include "common.h"
#include "lithcore_export.h"

#include <QNetworkAccessManager>
#include <QNetworkReply>
#include <QImage>
#include <QUrl>

// Base class for image upload backends. Implementations emit either success() with
// the resulting public URL or error() with a human-readable message.
class LITHCORE_EXPORT UploadBackend : public QObject {
    Q_OBJECT
public:
    using QObject::QObject;
    ~UploadBackend() override = default;

    // Uploads raw file bytes with an optional lowercase file suffix (without dot).
    virtual void upload(const QByteArray& data, const QString& suffix) = 0;

signals:
    void success(const QString& url);
    void error(const QString& message);

protected:
    // Generates a timestamped random filename with an optional suffix.
    static QString generateFilename(const QString& suffix);
    // Appends a percent-encoded filename to a base URL, ensuring a single slash separator.
    static QString joinBaseUrl(const QString& base, const QString& encodedName);
};

// Uploads images to Imgur via multipart/form-data using the configured Client-ID.
class LITHCORE_EXPORT ImgurUploadBackend : public UploadBackend {
    Q_OBJECT
public:
    using UploadBackend::UploadBackend;
    void upload(const QByteArray& data, const QString& suffix) override;
};

// Uploads images via FTP or explicit FTPS using FtpClient and keychain credentials.
class LITHCORE_EXPORT FtpUploadBackend : public UploadBackend {
    Q_OBJECT
public:
    using UploadBackend::UploadBackend;
    void upload(const QByteArray& data, const QString& suffix) override;
};

// Uploads images to a generic HTTP/HTTPS endpoint via PUT or POST (multipart or raw body).
class LITHCORE_EXPORT HttpUploadBackend : public UploadBackend {
    Q_OBJECT
public:
    using UploadBackend::UploadBackend;
    void upload(const QByteArray& data, const QString& suffix) override;
};

// QML singleton that selects the configured UploadBackend and tracks upload state.
class LITHCORE_EXPORT Uploader : public QObject {
    Q_OBJECT
    QML_ELEMENT
    QML_SINGLETON
    PROPERTY(bool, working)
public:
    explicit Uploader(QObject* parent = nullptr);
    static Uploader* create(QQmlEngine* qmlEngine, QJSEngine* jsEngine) {
        Q_UNUSED(jsEngine)
        return new Uploader(qmlEngine);
    }


public slots:
    void pickImage();
    void upload(const QUrl& url);
    void uploadBinary(QImage data);
signals:
    void error(const QString& message);
    void success(const QString& url);

private:
    UploadBackend* createBackend();
    void dispatch(const QByteArray& data, const QString& suffix);
};

#endif  // UPLOADER_H
