#include "constants.h"

#include "../Core/colorutils.h"
#include "../Core/settings.h"
#include "../Core/lith.h"
#include "../Core/windowhelper.h"

FontSizes::FontSizes(QObject* parent)
    : QObject(parent)
    , m_settings(Lith::settingsGet()) {
    connect(m_settings, &Settings::baseFontPixelSizeChanged, this, &FontSizes::fontSizesChanged);
    connect(m_settings, &Settings::useBaseFontPixelSizeForMessagesChanged, this, &FontSizes::messageChanged);
    connect(m_settings, &Settings::messageFontPixelSizeChanged, this, &FontSizes::messageChanged);
    connect(this, &FontSizes::fontSizesChanged, this, [this]() {
        if (m_settings->useBaseFontPixelSizeForMessagesGet()) {
            emit messageChanged();
        }
    });
}

int FontSizes::tiny() const {
    return 0.8 * m_settings->baseFontPixelSizeGet();
}

int FontSizes::small() const {
    return 0.875 * m_settings->baseFontPixelSizeGet();
}

int FontSizes::regular() const {
    return m_settings->baseFontPixelSizeGet();
}

int FontSizes::medium() const {
    return 1.125 * m_settings->baseFontPixelSizeGet();
}

int FontSizes::large() const {
    return 1.25 * m_settings->baseFontPixelSizeGet();
}

int FontSizes::header() const {
    return 1.375 * m_settings->baseFontPixelSizeGet();
}

int FontSizes::message() const {
    if (m_settings->useBaseFontPixelSizeForMessagesGet()) {
        return regular();
    } else {
        return m_settings->messageFontPixelSizeGet();
    }
}

ControlProperties::ControlProperties(QObject* parent)
    : QObject(parent) {
    connect(WindowHelper::instance(), &WindowHelper::themeChanged, this, [this]() {
        ++m_themeRevision;
        emit themeRevisionChanged();
    });
}

QColor ControlProperties::desaturate(const QColor& color) {
    return QColor::fromHslF(0.0F, 0.0F, color.lightnessF(), color.alphaF());
}

QColor ControlProperties::subtleTint(const QColor& color, float tintRatio) {
    return ColorUtils::mixColors(color, desaturate(color), tintRatio);
}

namespace {
QColor roleColor(const QObject* p, const char* role) {
    if (!p) {
        return {};
    }
    return p->property(role).value<QColor>();
}
}  // namespace

QColor ControlProperties::focusColor(QObject* p) {
    return roleColor(p, "accent");
}

QColor ControlProperties::disabledText(QObject* p) {
    return ColorUtils::mixColors(roleColor(p, "windowText"), roleColor(p, "window"), disabledTextMix());
}

QColor ControlProperties::disabledButtonText(QObject* p) {
    return ColorUtils::mixColors(roleColor(p, "buttonText"), roleColor(p, "button"), disabledTextMix());
}

QColor ControlProperties::disabledButtonFill(QObject* p) {
    return desaturate(ColorUtils::mixColors(roleColor(p, "button"), roleColor(p, "window"), disabledButtonFillMix()));
}

QColor ControlProperties::disabledButtonBorder(QObject* p) {
    return desaturate(ColorUtils::mixColors(roleColor(p, "windowText"), roleColor(p, "window"), disabledButtonBorderMix()));
}

QColor ControlProperties::disabledInputFill(QObject* p) {
    return desaturate(ColorUtils::mixColors(roleColor(p, "window"), roleColor(p, "base"), disabledInputFillMix()));
}

QColor ControlProperties::disabledInputBorder(QObject* p) {
    return desaturate(ColorUtils::mixColors(roleColor(p, "windowText"), roleColor(p, "window"), inputBorderDisabledMix()));
}

QColor ControlProperties::buttonFill(QObject* p) {
    return roleColor(p, "button");
}

QColor ControlProperties::buttonHoverFill(QObject* p) {
    return ColorUtils::mixColors(roleColor(p, "windowText"), roleColor(p, "button"), buttonHoverMix());
}

QColor ControlProperties::buttonPressedFill(QObject* p) {
    return ColorUtils::mixColors(roleColor(p, "windowText"), roleColor(p, "button"), buttonPressedMix());
}

QColor ControlProperties::buttonBorder(QObject* p) {
    return ColorUtils::mixColors(roleColor(p, "windowText"), roleColor(p, "button"), buttonBorderNormalMix());
}

QColor ControlProperties::buttonHoverBorder(QObject* p) {
    return ColorUtils::mixColors(roleColor(p, "windowText"), roleColor(p, "button"), buttonBorderHoverMix());
}

QColor ControlProperties::buttonPressedBorder(QObject* p) {
    return ColorUtils::mixColors(roleColor(p, "windowText"), roleColor(p, "button"), buttonBorderPressedMix());
}

QColor ControlProperties::inputFill(QObject* p) {
    return roleColor(p, "base");
}

QColor ControlProperties::inputBorder(QObject* p) {
    return ColorUtils::mixColors(roleColor(p, "windowText"), roleColor(p, "window"), inputBorderNormalMix());
}

QColor ControlProperties::inputHoverBorder(QObject* p) {
    return ColorUtils::mixColors(roleColor(p, "windowText"), roleColor(p, "window"), inputBorderHoverMix());
}

QColor ControlProperties::sliderActiveTrack(QObject* p) {
    return roleColor(p, "accent");
}

QColor ControlProperties::sliderInactiveTrack(QObject* p) {
    return subtleTint(ColorUtils::mixColors(roleColor(p, "windowText"), roleColor(p, "window"), 0.16F), enabledSubtleTintMix());
}

QColor ControlProperties::sliderTrackBorder(QObject* p) {
    return subtleTint(ColorUtils::mixColors(roleColor(p, "windowText"), roleColor(p, "window"), 0.22F), enabledSubtleTintMix());
}

QColor ControlProperties::sliderDisabledActiveTrack(QObject* p) {
    return desaturate(ColorUtils::mixColors(roleColor(p, "windowText"), roleColor(p, "window"), 0.26F));
}

QColor ControlProperties::sliderDisabledInactiveTrack(QObject* p) {
    return desaturate(ColorUtils::mixColors(roleColor(p, "windowText"), roleColor(p, "window"), 0.08F));
}

QColor ControlProperties::sliderDisabledTrackBorder(QObject* p) {
    return desaturate(ColorUtils::mixColors(roleColor(p, "windowText"), roleColor(p, "window"), 0.10F));
}

QColor ControlProperties::tabButtonFill(QObject* p) {
    return subtleTint(roleColor(p, "button"), enabledSubtleTintMix());
}

QColor ControlProperties::tabButtonHoverFill(QObject* p) {
    return subtleTint(ColorUtils::mixColors(roleColor(p, "button"), roleColor(p, "buttonText"), 0.9F), enabledSubtleTintMix());
}

QColor ControlProperties::tabButtonPressedFill(QObject* p) {
    return subtleTint(ColorUtils::mixColors(roleColor(p, "button"), roleColor(p, "buttonText"), 0.75F), enabledSubtleTintMix());
}

QColor ControlProperties::tabButtonDisabledFill(QObject* p) {
    return desaturate(roleColor(p, "button"));
}

QColor ControlProperties::tabButtonUnderline(QObject* p) {
    return subtleTint(ColorUtils::mixColors(roleColor(p, "windowText"), roleColor(p, "window"), 0.22F), enabledSubtleTintMix());
}

QColor ControlProperties::tabButtonDisabledUnderline(QObject* p) {
    return desaturate(ColorUtils::mixColors(roleColor(p, "windowText"), roleColor(p, "window"), 0.22F));
}
