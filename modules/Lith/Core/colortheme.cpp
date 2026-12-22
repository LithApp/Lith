#include "colortheme.h"
#include "colorutils.h"

#include <QApplication>

QString ColorTheme::getIcon(const QString& name) {
    switch (m_group) {
        case DARK:
            return QStringLiteral("qrc:/navigation/dark/%1.png").arg(name);
        case LIGHT:
        default:
            return QStringLiteral("qrc:/navigation/light/%1.png").arg(name);
    }
}

QColor ColorTheme::dim(const QColor& color) {
    return color.lighter();
}

QPalette ColorTheme::palette() const {
    auto mix = &ColorUtils::mixColors;

    const bool isLight = (m_group == LIGHT);
    if (m_highContrast) {
        const QColor foreground = isLight ? QColor("#101010") : QColor("#ffffff");
        const QColor background = isLight ? QColor("#ffffff") : QColor("#080808");
        const QColor base = isLight ? QColor("#ffffff") : QColor("#000000");
        const QColor button = isLight ? QColor("#dedede") : QColor("#333333");
        const QColor accent = isLight ? QColor("#712918") : QColor("#e07b62");
        const QColor onAccent = isLight ? QColor("#ffffff") : QColor("#000000");
        const QColor disabledText = isLight ? QColor("#595959") : QColor("#b5b5b5");

        QPalette palette;
        palette.setColor(QPalette::WindowText, foreground);
        palette.setColor(QPalette::Text, foreground);
        palette.setColor(QPalette::ButtonText, foreground);
        palette.setColor(QPalette::Window, background);
        palette.setColor(QPalette::Base, base);
        palette.setColor(QPalette::AlternateBase, button);
        palette.setColor(QPalette::Button, button);
        palette.setColor(QPalette::Light, isLight ? QColor("#ffffff") : QColor("#aaaaaa"));
        palette.setColor(QPalette::Midlight, isLight ? QColor("#eeeeee") : QColor("#777777"));
        palette.setColor(QPalette::Mid, isLight ? QColor("#767676") : QColor("#999999"));
        palette.setColor(QPalette::Dark, isLight ? QColor("#595959") : QColor("#222222"));
        palette.setColor(QPalette::Shadow, Qt::black);
        palette.setColor(QPalette::Accent, accent);
        palette.setColor(QPalette::Highlight, accent);
        palette.setColor(QPalette::HighlightedText, onAccent);
        palette.setColor(QPalette::BrightText, foreground);
        palette.setColor(QPalette::ToolTipBase, background);
        palette.setColor(QPalette::ToolTipText, foreground);
        palette.setColor(QPalette::PlaceholderText, disabledText);
        palette.setColor(QPalette::Link, accent);
        palette.setColor(QPalette::LinkVisited, accent);
        palette.setColor(QPalette::Disabled, QPalette::WindowText, disabledText);
        palette.setColor(QPalette::Disabled, QPalette::Text, disabledText);
        palette.setColor(QPalette::Disabled, QPalette::ButtonText, disabledText);
        return palette;
    }

    QColor windowText = isLight ? QColor(0x28, 0x20, 0x19) : QColor(0xf3, 0xe9, 0xdc);
    QColor base = isLight ? QColor(0xfc, 0xf8, 0xf2) : QColor(0x15, 0x11, 0x0d);
    QColor window = isLight ? QColor(0xe9, 0xe2, 0xd8) : QColor(0x20, 0x1c, 0x18);
    QColor button = mix(isLight ? QColor(0xda, 0xd6, 0xd1) : QColor(0x3a, 0x36, 0x33), window, 0.80);
    QColor light = mix(Qt::white, button, isLight ? 0.55 : 0.16);
    QColor dark = mix(Qt::black, button, isLight ? 0.16 : 0.45);
    QColor mid = mix(windowText, window, isLight ? 0.22 : 0.20);
    QColor shadow = isLight ? QColor(0x00, 0x00, 0x00, 0x40) : QColor(0x00, 0x00, 0x00, 0x80);

    const QColor accent = isLight ? QColor(0x8f, 0x4a, 0x3a) : QColor(0x7d, 0x35, 0x29);
    const QColor highlight = accent;

    const QColor onAccent = (accent.lightnessF() > 0.58) ? QColor(0x14, 0x14, 0x14) : QColor(0xff, 0xff, 0xff);

    QPalette palette {windowText, button, light, dark, mid, windowText, onAccent, base, window};
    palette.setBrush(QPalette::Shadow, shadow);
    palette.setBrush(QPalette::Accent, accent);
    palette.setBrush(QPalette::Highlight, highlight);
    palette.setBrush(QPalette::HighlightedText, onAccent);
    palette.setBrush(QPalette::BrightText, mix(highlight, windowText, 0.7));
    palette.setBrush(QPalette::AlternateBase, mix(windowText, base, isLight ? 0.04 : 0.06));
    palette.setBrush(QPalette::Midlight, mix(light, button, 0.5));
    palette.setBrush(QPalette::ToolTipBase, isLight ? QColor(0x2e, 0x25, 0x1d) : QColor(0x36, 0x2c, 0x24));
    palette.setBrush(QPalette::ToolTipText, QColor(0xf8, 0xf1, 0xe6));

    palette.setBrush(QPalette::Disabled, QPalette::Accent, mix(accent, window, 0.45));
    palette.setBrush(QPalette::Disabled, QPalette::Window, window);
    palette.setBrush(QPalette::Disabled, QPalette::WindowText, mix(windowText, window, 0.55));
    palette.setBrush(QPalette::Disabled, QPalette::Text, mix(windowText, window, 0.55));
    const QColor disabledButtonRaw = mix(button, window, 0.45);
    palette.setBrush(QPalette::Disabled, QPalette::Button, QColor::fromHslF(0.0F, 0.0F, disabledButtonRaw.lightnessF()));
    palette.setBrush(QPalette::Disabled, QPalette::ButtonText, mix(windowText, window, 0.55));
    return palette;
}
