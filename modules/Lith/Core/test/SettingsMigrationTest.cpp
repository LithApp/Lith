#include <QProcess>
#include <QSettings>
#include <QTemporaryDir>
#include <QtTest/QtTest>

#include "settings.h"

class SettingsMigrationTest : public QObject {
    Q_OBJECT

private slots:
    void themeSetting_data() {
        QTest::addColumn<int>("legacyValue");
        QTest::addColumn<int>("newValue");
        QTest::addColumn<bool>("expected");

        QTest::newRow("legacy-enabled") << 1 << -1 << true;
        QTest::newRow("legacy-disabled") << 0 << -1 << false;
        QTest::newRow("new-enabled") << -1 << 1 << true;
        QTest::newRow("new-disabled") << -1 << 0 << false;
        QTest::newRow("new-enabled-wins") << 0 << 1 << true;
        QTest::newRow("new-disabled-wins") << 1 << 0 << false;
        QTest::newRow("default") << -1 << -1 << false;
    }

    void themeSetting() {
        QFETCH(int, legacyValue);
        QFETCH(int, newValue);
        QFETCH(bool, expected);

        QTemporaryDir directory;
        QVERIFY(directory.isValid());
        QSettings::setDefaultFormat(QSettings::IniFormat);
        QSettings::setPath(QSettings::IniFormat, QSettings::UserScope, directory.path());
        QSettings stored;
        stored.setValue(QStringLiteral("encryptedCredentials"), false);
        if (legacyValue >= 0) {
            stored.setValue(QStringLiteral("useTrueBlackWithDarkTheme"), legacyValue != 0);
        }
        if (newValue >= 0) {
            stored.setValue(QStringLiteral("useHighContrastTheme"), newValue != 0);
        }
        stored.sync();
        QCOMPARE(stored.status(), QSettings::NoError);

        QProcess child;
        child.start(QCoreApplication::applicationFilePath(), {QStringLiteral("--load-settings"), directory.path()});
        QVERIFY2(child.waitForStarted(), qPrintable(child.errorString()));
        QVERIFY2(child.waitForFinished(10000), qPrintable(child.errorString()));
        QCOMPARE(child.exitStatus(), QProcess::NormalExit);
        QCOMPARE(child.exitCode(), expected ? 10 : 11);

        stored.sync();
        QCOMPARE(stored.status(), QSettings::NoError);
        QVERIFY(!stored.contains(QStringLiteral("useTrueBlackWithDarkTheme")));
        QCOMPARE(stored.contains(QStringLiteral("useHighContrastTheme")), legacyValue >= 0 || newValue >= 0);
        if (legacyValue >= 0 || newValue >= 0) {
            QCOMPARE(stored.value(QStringLiteral("useHighContrastTheme")).toBool(), expected);
        }
    }
};

int main(int argc, char* argv[]) {
    QCoreApplication app(argc, argv);
    QCoreApplication::setOrganizationName(QStringLiteral("LithSettingsMigrationTest"));
    QCoreApplication::setApplicationName(QStringLiteral("SettingsMigrationTest"));

    const auto args = app.arguments();
    if (args.size() == 3 && args.at(1) == QStringLiteral("--load-settings")) {
        QSettings::setDefaultFormat(QSettings::IniFormat);
        QSettings::setPath(QSettings::IniFormat, QSettings::UserScope, args.at(2));
        auto* settings = Settings::instance();
        if (!settings->isReady()) {
            return 1;
        }
        return settings->useHighContrastThemeGet() ? 10 : 11;
    }

    SettingsMigrationTest test;
    return QTest::qExec(&test, argc, argv);
}

#include "SettingsMigrationTest.moc"
