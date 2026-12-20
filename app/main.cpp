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

#include "settings.h"
#include "lith.h"
#include "windowhelper.h"

#include <memory>

#include <QApplication>
#include <QDirIterator>
#include <QFileSystemWatcher>
#include <QFont>
#include <QFontDatabase>
#include <QIcon>
#include <QMetaType>
#include <QPalette>
#include <QQmlAbstractUrlInterceptor>
#include <QQmlApplicationEngine>
#include <QQmlContext>
#include <QQmlEngine>
#include <QQuickStyle>
#include <QTimer>
#include <QCommandLineParser>
#include <QCommandLineOption>

#include <QtQml/qqmlextensionplugin.h>
// NOLINTBEGIN
// Q_IMPORT_QML_PLUGIN(Lith_UIPlugin)
// Q_IMPORT_QML_PLUGIN(Lith_StylePlugin)
// Q_IMPORT_QML_PLUGIN(Lith_CorePlugin)
#ifdef Q_OS_WASM
Q_IMPORT_PLUGIN(QWasmIntegrationPlugin)
#endif
// NOLINTEND

namespace {
    ConstLatin1String c_replayFileOption("replay");
    ConstLatin1String c_hotReloadOption("hot-reload");

    Q_GLOBAL_STATIC(
        QList<QCommandLineOption>, c_options,
        {QCommandLineOption(
             c_replayFileOption, QStringLiteral("(For debugging) Replay recorded incoming network traffic."), QStringLiteral("path"),
             QString()
         ),
         QCommandLineOption(
             c_hotReloadOption, QStringLiteral("(For development) Watch and live-reload QML files from modules/Lith/{UI,Style}.")
         )}
    )

    class HotReloadInterceptor : public QQmlAbstractUrlInterceptor {
    public:
        HotReloadInterceptor(const QString& sourceDir, QFileSystemWatcher* watcher)
            : m_stylePrefix(QDir(sourceDir).filePath(QStringLiteral("modules/Lith/Style/")))
            , m_uiPrefix(QDir(sourceDir).filePath(QStringLiteral("modules/Lith/UI/")))
            , m_watcher(watcher) {
            watchDirectory(m_stylePrefix);
            watchDirectory(m_uiPrefix);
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
            } else if (urlStr.startsWith(QStringLiteral("qrc:/qt/qml/Lith/UI/"))) {
                urlStr.replace(QStringLiteral("qrc:/qt/qml/Lith/UI/"), m_uiPrefix);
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
        const QString m_uiPrefix;
        QFileSystemWatcher* m_watcher = nullptr;
    };
}  // namespace


int main(int argc, char* argv[]) {
    QCoreApplication::setOrganizationName("Lith");
    QCoreApplication::setOrganizationDomain("lith.app");
    QCoreApplication::setApplicationName("Lith");
    if (QStringLiteral(LITH_PROJECT_VERSION) == QStringLiteral("0.0.0")) {
        if (QStringLiteral(LITH_GIT_STATE).isEmpty()) {
            QCoreApplication::setApplicationVersion(QStringLiteral(
                "Unknown version, please report this to https://github.com/LithApp/Lith and mention your platform and where you got this package."
            ));
        } else {
            QCoreApplication::setApplicationVersion(QStringLiteral(LITH_GIT_STATE));
        }
    } else {
        QCoreApplication::setApplicationVersion(QStringLiteral(LITH_PROJECT_VERSION));
    }

    QApplication app(argc, argv);
    QCommandLineParser cmdLine;
    cmdLine.setApplicationDescription(QStringLiteral(
        "                    ===== WeeChat relay client =====\n"
        "Homepage: https://github.com/LithApp/Lith"
    ));
    cmdLine.addOptions(*c_options);
    cmdLine.addHelpOption();
    cmdLine.addVersionOption();
    cmdLine.process(app);

    app.setWindowIcon(QIcon(":/icon.png"));

    QQmlApplicationEngine engine;
    engine.addImportPath(QStringLiteral(":/"));
    // This is used when installed, varies by platform
    engine.addImportPath(QStringLiteral(LITH_INSTALL_MODULEDIR));
    engine.addImportPath(QStringLiteral("./modules"));
    // This is used when running from the build folder only
    engine.addImportPath(QStringLiteral("../../../../modules"));
    engine.addImportPath(QStringLiteral("../../.."));
    engine.addImportPath(QStringLiteral("../modules"));
    QObject::connect(&engine, &QQmlApplicationEngine::objectCreated, [&app](QObject* object, const QUrl& url) {
        Q_UNUSED(url)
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

    // Initialize UI helpers and fonts
    Settings::instance();
    WindowHelper::instance();  // Needs to happen after Settings
    Lith::instance();
    auto fontFamilyFromSettings = Lith::settingsGet()->baseFontFamilyGet();
#if defined(Q_OS_IOS) || defined(Q_OS_MACOS)
    QFont font("Menlo");
#else
    QFontDatabase::addApplicationFont(":/fonts/Inconsolata-Variable.ttf");
    QFont font("Inconsolata");
#endif
    if (fontFamilyFromSettings.length() != 0) {  // fontFamilyFromSettings could be NULL (unlikely) or empty (not so unlikely)
        // if the font doesn't exist, it doesn't matter atm, Qt fallsback to a monospace font on our behalf
        font = QFont(fontFamilyFromSettings);
    }
    font.setStyleHint(QFont::Monospace);
    font.setPixelSize(Settings::instance()->baseFontPixelSizeGet());
    app.setFont(font);

    // Start the engine
    std::unique_ptr<QFileSystemWatcher> watcher;
    std::unique_ptr<HotReloadInterceptor> hotReloadInterceptor;
    QTimer reloadTimer;
    if (cmdLine.isSet(c_hotReloadOption)) {
        const auto sourceDir = QStringLiteral(LITH_SOURCE_DIR);
        watcher = std::make_unique<QFileSystemWatcher>();
        hotReloadInterceptor = std::make_unique<HotReloadInterceptor>(sourceDir, watcher.get());
        engine.addUrlInterceptor(hotReloadInterceptor.get());
        qInfo() << "Hot reload enabled, watching:" << sourceDir;

        reloadTimer.setSingleShot(true);
        reloadTimer.setInterval(120);
        auto scheduleReload = [&reloadTimer, &hotReloadInterceptor](const QString& changedPath) {
            // Re-add files replaced atomically by editors (write-temp + rename).
            hotReloadInterceptor->watchDirectory(hotReloadInterceptor->m_stylePrefix);
            hotReloadInterceptor->watchDirectory(hotReloadInterceptor->m_uiPrefix);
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
            auto rootObjects = engine.rootObjects();
            QMetaObject::invokeMethod(rootObjects.first(), "reloadMainView");
            qInfo() << "Hot reload complete";
        });
    }

    engine.load(QUrl(QLatin1String("qrc:/qt/qml/App/main.qml")));
    return app.exec();
}
