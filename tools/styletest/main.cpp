// Lith
// Copyright (C) 2026 Martin Bříza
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

#include "colortheme.h"
#include "lith.h"
#include "settings.h"
#include "windowhelper.h"

#include <memory>

#include <QApplication>
#include <QDir>
#include <QDirIterator>
#include <QFileInfo>
#include <QFileSystemWatcher>
#include <QFont>
#include <QFontDatabase>
#include <QIcon>
#include <QQmlAbstractUrlInterceptor>
#include <QQmlApplicationEngine>
#include <QQmlContext>
#include <QQuickWindow>
#include <QScreen>
#include <QTimer>

namespace {
    // Intercepts Lith.Style and StyleTest QML URLs so edits load directly from disk.
    class HotReloadInterceptor : public QQmlAbstractUrlInterceptor {
    public:
        HotReloadInterceptor(const QString& sourceDir, QFileSystemWatcher* watcher)
            : m_stylePrefix(QDir(sourceDir).filePath(QStringLiteral("modules/Lith/Style/")))
            , m_galleryPrefix(QDir(sourceDir).filePath(QStringLiteral("tools/styletest/")))
            , m_watcher(watcher) {
            watchDirectory(m_stylePrefix);
            watchDirectory(m_galleryPrefix);
        }

        QUrl intercept(const QUrl& path, DataType type) override {
            Q_UNUSED(type)
            auto urlStr = path.toString(QUrl::RemoveQuery | QUrl::RemoveFragment);
            if (urlStr.endsWith(QStringLiteral("qmldir"))) {
                return path;
            }
            if (urlStr.startsWith(QStringLiteral("qrc:/qt/qml/Lith/Style/"))) {
                urlStr.replace(QStringLiteral("qrc:/qt/qml/Lith/Style/"), m_stylePrefix);
                if (QFileInfo::exists(urlStr)) {
                    m_watcher->addPath(urlStr);
                    return QUrl::fromLocalFile(urlStr);
                }
            } else if (urlStr.startsWith(QStringLiteral("qrc:/qt/qml/StyleTest/"))) {
                urlStr.replace(QStringLiteral("qrc:/qt/qml/StyleTest/"), m_galleryPrefix);
                if (QFileInfo::exists(urlStr)) {
                    m_watcher->addPath(urlStr);
                    return QUrl::fromLocalFile(urlStr);
                }
            }
            return path;
        }

        void watchDirectory(const QString& dirPath) {
            if (!QDir(dirPath).exists()) {
                return;
            }
            m_watcher->addPath(dirPath);
            QDirIterator it(dirPath, {QStringLiteral("*.qml")}, QDir::Files, QDirIterator::Subdirectories);
            while (it.hasNext()) {
                m_watcher->addPath(it.next());
            }
            QDirIterator dirIt(dirPath, QDir::Dirs | QDir::NoDotAndDotDot, QDirIterator::Subdirectories);
            while (dirIt.hasNext()) {
                m_watcher->addPath(dirIt.next());
            }
        }

        const QString m_stylePrefix;
        const QString m_galleryPrefix;
        QFileSystemWatcher* m_watcher = nullptr;
    };
}  // namespace

int main(int argc, char* argv[]) {
    QCoreApplication::setOrganizationName(QStringLiteral("Lith"));
    QCoreApplication::setOrganizationDomain(QStringLiteral("lith.app"));
    QCoreApplication::setApplicationName(QStringLiteral("Lith"));

    QApplication app(argc, argv);
    app.setWindowIcon(QIcon(QStringLiteral(":/icon.png")));

    Settings::instance();
    WindowHelper::instance();
    Lith::instance();

    QFontDatabase::addApplicationFont(QStringLiteral(":/fonts/Inconsolata-Variable.ttf"));
    QFont font(QStringLiteral("Inconsolata"));
    font.setStyleHint(QFont::Monospace);
    font.setPixelSize(Settings::instance()->baseFontPixelSizeGet());
    app.setFont(font);

    QQmlApplicationEngine engine;
    engine.addImportPath(QStringLiteral(":/"));
    engine.addImportPath(QStringLiteral(LITH_INSTALL_MODULEDIR));
    engine.addImportPath(QStringLiteral("./modules"));
    engine.addImportPath(QStringLiteral("../../../../modules"));
    engine.addImportPath(QStringLiteral("../../.."));
    engine.addImportPath(QStringLiteral("../modules"));

    auto paletteToMap = [](const QPalette& p) {
        return QVariantMap {
            {QStringLiteral("window"), p.color(QPalette::Window)},
            {QStringLiteral("windowText"), p.color(QPalette::WindowText)},
            {QStringLiteral("base"), p.color(QPalette::Base)},
            {QStringLiteral("alternateBase"), p.color(QPalette::AlternateBase)},
            {QStringLiteral("text"), p.color(QPalette::Text)},
            {QStringLiteral("button"), p.color(QPalette::Button)},
            {QStringLiteral("buttonText"), p.color(QPalette::ButtonText)},
            {QStringLiteral("light"), p.color(QPalette::Light)},
            {QStringLiteral("dark"), p.color(QPalette::Dark)},
            {QStringLiteral("mid"), p.color(QPalette::Mid)},
            {QStringLiteral("accent"), p.color(QPalette::Accent)},
            {QStringLiteral("highlight"), p.color(QPalette::Highlight)},
            {QStringLiteral("highlightedText"), p.color(QPalette::HighlightedText)},
        };
    };
    const auto lightPal = WindowHelper::instance()->darkThemeGet()
        ? WindowHelper::instance()->inverseTheme().palette()
        : WindowHelper::instance()->currentTheme().palette();
    const auto darkPal = WindowHelper::instance()->darkThemeGet()
        ? WindowHelper::instance()->currentTheme().palette()
        : WindowHelper::instance()->inverseTheme().palette();
    engine.rootContext()->setContextProperty(QStringLiteral("lightThemePalette"), paletteToMap(lightPal));
    engine.rootContext()->setContextProperty(QStringLiteral("darkThemePalette"), paletteToMap(darkPal));

    QObject::connect(&engine, &QQmlApplicationEngine::objectCreated, [&app](QObject* object, const QUrl& url) {
        Q_UNUSED(url)
        if (!object) {
            return;
        }
        if (app.platformName() == QStringLiteral("vnc") || qEnvironmentVariableIsSet("LITH_FIT_SCREEN")) {
            if (auto* window = qobject_cast<QQuickWindow*>(object)) {
                if (auto* screen = app.primaryScreen()) {
                    window->setGeometry(screen->geometry());
                    QObject::connect(screen, &QScreen::geometryChanged, window, [window](const QRect& geo) {
                        window->setGeometry(geo);
                    });
                }
            }
        }
    });

    // Live reload is always enabled for LithStyleTest without requiring CLI flags.
    const auto sourceDir = QStringLiteral(LITH_SOURCE_DIR);
    auto watcher = std::make_unique<QFileSystemWatcher>();
    auto hotReloadInterceptor = std::make_unique<HotReloadInterceptor>(sourceDir, watcher.get());
    engine.addUrlInterceptor(hotReloadInterceptor.get());
    qInfo() << "LithStyleTest hot reload enabled, watching:" << sourceDir;

    QTimer reloadTimer;
    reloadTimer.setSingleShot(true);
    reloadTimer.setInterval(120);
    auto scheduleReload = [&reloadTimer, &hotReloadInterceptor](const QString& changedPath) {
        hotReloadInterceptor->watchDirectory(hotReloadInterceptor->m_stylePrefix);
        hotReloadInterceptor->watchDirectory(hotReloadInterceptor->m_galleryPrefix);
        qInfo() << "Hot reload triggered by:" << changedPath;
        reloadTimer.start();
    };
    QObject::connect(watcher.get(), &QFileSystemWatcher::fileChanged, &app, scheduleReload);
    QObject::connect(watcher.get(), &QFileSystemWatcher::directoryChanged, &app, scheduleReload);
    QObject::connect(&reloadTimer, &QTimer::timeout, &app, [&engine]() {
        if (engine.rootObjects().isEmpty()) {
            return;
        }
        engine.trimComponentCache();
        engine.clearComponentCache();
        QMetaObject::invokeMethod(engine.rootObjects().first(), "reloadGallery");
        qInfo() << "Hot reload complete";
    });

    QObject::connect(&engine, &QQmlApplicationEngine::warnings, [](const QList<QQmlError>& warnings) {
        for (const auto& w : warnings) {
            fprintf(stderr, "QML: %s\n", qPrintable(w.toString()));
        }
        fflush(stderr);
    });

    engine.load(QUrl(QStringLiteral("qrc:/qt/qml/StyleTest/main.qml")));
    return app.exec();
}
