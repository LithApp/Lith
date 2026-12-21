#include <QApplication>
#include <QQmlComponent>
#include <QQmlContext>
#include <QQmlEngine>
#include <QQuickStyle>
#include <QSettings>
#include <QTemporaryDir>
#include <QtTest/QtTest>

#include <algorithm>
#include <cmath>
#include <memory>

#include "colortheme.h"
#include "settings.h"
#include "windowhelper.h"

namespace {
double luminance(const QColor& color) {
    auto linear = [](double channel) {
        return channel <= 0.04045 ? channel / 12.92 : std::pow((channel + 0.055) / 1.055, 2.4);
    };
    return 0.2126 * linear(color.redF()) + 0.7152 * linear(color.greenF()) + 0.0722 * linear(color.blueF());
}

double contrast(const QColor& first, const QColor& second) {
    const double a = luminance(first);
    const double b = luminance(second);
    return (std::max(a, b) + 0.05) / (std::min(a, b) + 0.05);
}

QVariantMap paletteMap(const QPalette& palette) {
    return {
        {QStringLiteral("window"), palette.color(QPalette::Window)},
        {QStringLiteral("windowText"), palette.color(QPalette::WindowText)},
        {QStringLiteral("base"), palette.color(QPalette::Base)},
        {QStringLiteral("alternateBase"), palette.color(QPalette::AlternateBase)},
        {QStringLiteral("text"), palette.color(QPalette::Text)},
        {QStringLiteral("button"), palette.color(QPalette::Button)},
        {QStringLiteral("buttonText"), palette.color(QPalette::ButtonText)},
        {QStringLiteral("light"), palette.color(QPalette::Light)},
        {QStringLiteral("dark"), palette.color(QPalette::Dark)},
        {QStringLiteral("mid"), palette.color(QPalette::Mid)},
        {QStringLiteral("accent"), palette.color(QPalette::Accent)},
        {QStringLiteral("highlight"), palette.color(QPalette::Highlight)},
        {QStringLiteral("highlightedText"), palette.color(QPalette::HighlightedText)},
    };
}
}  // namespace

class ThemePaletteTest : public QObject {
    Q_OBJECT

private slots:
    void highContrastPalette_data() {
        QTest::addColumn<bool>("dark");
        QTest::newRow("light") << false;
        QTest::newRow("dark") << true;
    }

    void highContrastPalette() {
        QFETCH(bool, dark);
        const auto& theme = dark ? *blackTheme : *lightTheme;
        const auto normal = dark ? darkTheme->palette() : lightTheme->palette();
        const auto high = theme.withHighContrast().palette();

        QVERIFY(contrast(high.color(QPalette::WindowText), high.color(QPalette::Window)) >= 7.0);
        QVERIFY(contrast(high.color(QPalette::Text), high.color(QPalette::Base)) >= 7.0);
        QVERIFY(contrast(high.color(QPalette::ButtonText), high.color(QPalette::Button)) >= 7.0);
        QVERIFY(contrast(high.color(QPalette::HighlightedText), high.color(QPalette::Highlight)) >= 7.0);
        QVERIFY(contrast(high.color(QPalette::Accent), high.color(QPalette::Window)) >= 3.0);
        QVERIFY(contrast(high.color(QPalette::Disabled, QPalette::WindowText), high.color(QPalette::Disabled, QPalette::Window)) >= 4.5);
        QVERIFY(contrast(high.color(QPalette::Disabled, QPalette::ButtonText), high.color(QPalette::Disabled, QPalette::Button)) >= 4.5);
        QVERIFY(contrast(high.color(QPalette::WindowText), high.color(QPalette::Window))
                > contrast(normal.color(QPalette::WindowText), normal.color(QPalette::Window)));
    }

    void appliesSelectedPalette() {
        auto* settings = Settings::instance();
        auto* helper = WindowHelper::instance();
        // Avoid migrating real keychain entries while processing theme-change timers.
        QCoreApplication::removePostedEvents(settings, QEvent::MetaCall);

        for (bool dark : {false, true}) {
            for (bool highContrast : {false, true}) {
                settings->forceLightThemeSet(!dark);
                settings->forceDarkThemeSet(dark);
                settings->useHighContrastThemeSet(highContrast);

                const auto& theme = dark ? (highContrast ? *blackTheme : *darkTheme) : *lightTheme;
                const auto expected = highContrast ? theme.withHighContrast().palette() : theme.palette();
                QTRY_COMPARE_WITH_TIMEOUT(qApp->palette(), expected, 1000);
                QCOMPARE(helper->darkThemeGet(), dark);
                QCOMPARE(helper->useBlackGet(), dark && highContrast);
                QCOMPARE(helper->currentTheme().palette(), expected);
                const auto& inverseTheme = dark ? *lightTheme : (highContrast ? *blackTheme : *darkTheme);
                const auto inverse = highContrast ? inverseTheme.withHighContrast().palette() : inverseTheme.palette();
                QCOMPARE(helper->inverseTheme().palette(), inverse);
            }
        }
    }

    void galleryColumns() {
        QQmlEngine engine;
        engine.addImportPath(QStringLiteral(LITH_TEST_BUILD_DIR "/modules"));
        const auto light = lightTheme->palette();
        const auto dark = darkTheme->palette();
        const auto lightHigh = lightTheme->withHighContrast().palette();
        const auto darkHigh = blackTheme->withHighContrast().palette();
        engine.rootContext()->setContextProperty(QStringLiteral("lightThemePalette"), paletteMap(light));
        engine.rootContext()->setContextProperty(QStringLiteral("darkThemePalette"), paletteMap(dark));
        engine.rootContext()->setContextProperty(QStringLiteral("highContrastLightThemePalette"), paletteMap(lightHigh));
        engine.rootContext()->setContextProperty(QStringLiteral("highContrastDarkThemePalette"), paletteMap(darkHigh));

        QQmlComponent component(&engine, QUrl::fromLocalFile(QStringLiteral(LITH_TEST_SOURCE_DIR "/tools/styletest/Gallery.qml")));
        std::unique_ptr<QObject> gallery(component.create());
        QVERIFY2(gallery, qPrintable(component.errorString()));
        QMap<QString, QPalette> remaining {
            {QStringLiteral("Light"), light},
            {QStringLiteral("High contrast Light"), lightHigh},
            {QStringLiteral("Dark"), dark},
            {QStringLiteral("High contrast Dark"), darkHigh},
        };
        for (auto* object : gallery->findChildren<QObject*>()) {
            const auto heading = object->property("heading");
            if (!heading.isValid()) {
                continue;
            }
            const auto name = heading.toString();
            QVERIFY2(remaining.contains(name), qPrintable(name));
            const auto palette = remaining.take(name);
            QCOMPARE(object->property("bgColor").value<QColor>(), palette.color(QPalette::Window));
            QCOMPARE(object->property("fgColor").value<QColor>(), palette.color(QPalette::WindowText));
        }
        QVERIFY(remaining.isEmpty());
    }
};

int main(int argc, char* argv[]) {
    QCoreApplication::setOrganizationName(QStringLiteral("LithThemePaletteTest"));
    QCoreApplication::setApplicationName(QStringLiteral("ThemePaletteTest"));
    QTemporaryDir directory;
    if (!directory.isValid()) {
        return 1;
    }
    QSettings::setDefaultFormat(QSettings::IniFormat);
    QSettings::setPath(QSettings::IniFormat, QSettings::UserScope, directory.path());
    QApplication app(argc, argv);
    QQuickStyle::setStyle(QStringLiteral("Lith.Style"));
    QSettings stored;
    stored.setValue(QStringLiteral("encryptedCredentials"), false);
    stored.sync();
    if (stored.status() != QSettings::NoError) {
        return 1;
    }
    ThemePaletteTest test;
    return QTest::qExec(&test, argc, argv);
}

#include "ThemePaletteTest.moc"
