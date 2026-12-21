#pragma once

#include <QColor>
#include <QObject>
#include <QQmlEngine>

class Settings;
class FontSizes : public QObject {
    Q_OBJECT
    QML_ELEMENT
    QML_SINGLETON
    Q_PROPERTY(int tiny READ tiny NOTIFY fontSizesChanged)
    Q_PROPERTY(int small READ small NOTIFY fontSizesChanged)
    Q_PROPERTY(int regular READ regular NOTIFY fontSizesChanged)
    Q_PROPERTY(int medium READ medium NOTIFY fontSizesChanged)
    Q_PROPERTY(int large READ large NOTIFY fontSizesChanged)
    Q_PROPERTY(int header READ header NOTIFY fontSizesChanged)

    Q_PROPERTY(int message READ message NOTIFY messageChanged)
public:
    explicit FontSizes(QObject* parent = nullptr);

    int tiny() const;
    int small() const;
    int regular() const;
    int medium() const;
    int large() const;
    int header() const;

    int message() const;
signals:
    void fontSizesChanged();
    void messageChanged();

private:
    Settings* m_settings = nullptr;
};

class ControlProperties : public QObject {
    Q_OBJECT
    QML_ELEMENT
    QML_SINGLETON

    // Radii & borders
    Q_PROPERTY(qreal buttonRadius READ buttonRadius CONSTANT)
    Q_PROPERTY(qreal checkBoxRadius READ checkBoxRadius CONSTANT)
    Q_PROPERTY(qreal borderWidth READ borderWidth CONSTANT)
    Q_PROPERTY(qreal focusRingWidth READ focusRingWidth CONSTANT)
    Q_PROPERTY(qreal focusRingOffset READ focusRingOffset CONSTANT)

    // Dimensions & spacing
    Q_PROPERTY(qreal buttonMinHeight READ buttonMinHeight CONSTANT)
    Q_PROPERTY(qreal buttonVerticalPadding READ buttonVerticalPadding CONSTANT)
    Q_PROPERTY(qreal buttonHorizontalPadding READ buttonHorizontalPadding CONSTANT)
    Q_PROPERTY(qreal buttonSpacing READ buttonSpacing CONSTANT)
    Q_PROPERTY(qreal buttonIconSize READ buttonIconSize CONSTANT)
    Q_PROPERTY(qreal inputPadding READ inputPadding CONSTANT)
    Q_PROPERTY(qreal inputHeight READ inputHeight CONSTANT)
    Q_PROPERTY(qreal spinBoxHeight READ spinBoxHeight CONSTANT)
    Q_PROPERTY(qreal spinBoxButtonWidth READ spinBoxButtonWidth CONSTANT)
    Q_PROPERTY(qreal indicatorSize READ indicatorSize CONSTANT)
    Q_PROPERTY(qreal controlSpacing READ controlSpacing CONSTANT)
    Q_PROPERTY(qreal switchWidth READ switchWidth CONSTANT)
    Q_PROPERTY(qreal switchInset READ switchInset CONSTANT)
    Q_PROPERTY(qreal sliderTrackThickness READ sliderTrackThickness CONSTANT)
    Q_PROPERTY(qreal sliderHandleDiameter READ sliderHandleDiameter CONSTANT)
    Q_PROPERTY(qreal sliderTickSize READ sliderTickSize CONSTANT)
    Q_PROPERTY(qreal sliderTrackExtension READ sliderTrackExtension CONSTANT)

    // Animation
    Q_PROPERTY(int fastAnimationDuration READ fastAnimationDuration CONSTANT)
    Q_PROPERTY(int stateAnimationDuration READ stateAnimationDuration CONSTANT)
    Q_PROPERTY(int mediumAnimationDuration READ mediumAnimationDuration CONSTANT)
    Q_PROPERTY(int toggleAnimationDuration READ toggleAnimationDuration CONSTANT)
    Q_PROPERTY(int switchThumbAnimationDuration READ switchThumbAnimationDuration CONSTANT)
    Q_PROPERTY(int scrollBarFadeDelay READ scrollBarFadeDelay CONSTANT)
    Q_PROPERTY(int scrollBarFadeDuration READ scrollBarFadeDuration CONSTANT)
    Q_PROPERTY(int busyIndicatorPeriod READ busyIndicatorPeriod CONSTANT)
    Q_PROPERTY(int themeRevision READ themeRevision NOTIFY themeRevisionChanged)

    // Color mix ratios
    Q_PROPERTY(float disabledTextMix READ disabledTextMix CONSTANT)
    Q_PROPERTY(float buttonHoverMix READ buttonHoverMix CONSTANT)
    Q_PROPERTY(float buttonPressedMix READ buttonPressedMix CONSTANT)
    Q_PROPERTY(float buttonBorderNormalMix READ buttonBorderNormalMix CONSTANT)
    Q_PROPERTY(float buttonBorderHoverMix READ buttonBorderHoverMix CONSTANT)
    Q_PROPERTY(float buttonBorderPressedMix READ buttonBorderPressedMix CONSTANT)
    Q_PROPERTY(float inputBorderNormalMix READ inputBorderNormalMix CONSTANT)
    Q_PROPERTY(float inputBorderHoverMix READ inputBorderHoverMix CONSTANT)
    Q_PROPERTY(float inputBorderDisabledMix READ inputBorderDisabledMix CONSTANT)
    Q_PROPERTY(float disabledButtonFillMix READ disabledButtonFillMix CONSTANT)
    Q_PROPERTY(float disabledButtonBorderMix READ disabledButtonBorderMix CONSTANT)
    Q_PROPERTY(float disabledInputFillMix READ disabledInputFillMix CONSTANT)
    Q_PROPERTY(float enabledSubtleTintMix READ enabledSubtleTintMix CONSTANT)

public:
    static ControlProperties* create(QQmlEngine* qmlEngine, QJSEngine* jsEngine) {
        Q_UNUSED(jsEngine)
        return new ControlProperties(qmlEngine);
    }

    static qreal buttonRadius() { return 4.0; }
    static qreal checkBoxRadius() { return 5.0; }
    static qreal borderWidth() { return 1.0; }
    static qreal focusRingWidth() { return 2.0; }
    static qreal focusRingOffset() { return 3.0; }

    static qreal buttonMinHeight() { return 34.0; }
    static qreal buttonVerticalPadding() { return 6.0; }
    static qreal buttonHorizontalPadding() { return 8.0; }
    static qreal buttonSpacing() { return 6.0; }
    static qreal buttonIconSize() { return 18.0; }
    static qreal inputPadding() { return 8.0; }
    static qreal inputHeight() { return 36.0; }
    static qreal spinBoxHeight() { return 32.0; }
    static qreal spinBoxButtonWidth() { return 32.0; }
    static qreal indicatorSize() { return 22.0; }
    static qreal controlSpacing() { return 8.0; }
    static qreal switchWidth() { return 40.0; }
    static qreal switchInset() { return 3.0; }
    static qreal sliderTrackThickness() { return 10.0; }
    static qreal sliderHandleDiameter() { return 24.0; }
    static qreal sliderTickSize() { return 4.0; }
    static qreal sliderTrackExtension() { return 7.0; }

    static int fastAnimationDuration() { return 60; }
    static int stateAnimationDuration() { return 80; }
    static int mediumAnimationDuration() { return 100; }
    static int toggleAnimationDuration() { return 120; }
    static int switchThumbAnimationDuration() { return 130; }
    static int scrollBarFadeDelay() { return 450; }
    static int scrollBarFadeDuration() { return 200; }
    static int busyIndicatorPeriod() { return 900; }

    static float disabledTextMix() { return 0.55F; }
    static float buttonHoverMix() { return 0.08F; }
    static float buttonPressedMix() { return 0.30F; }
    static float buttonBorderNormalMix() { return 0.16F; }
    static float buttonBorderHoverMix() { return 0.28F; }
    static float buttonBorderPressedMix() { return 0.45F; }
    static float inputBorderNormalMix() { return 0.28F; }
    static float inputBorderHoverMix() { return 0.45F; }
    static float inputBorderDisabledMix() { return 0.14F; }
    static float disabledButtonFillMix() { return 0.45F; }
    static float disabledButtonBorderMix() { return 0.10F; }
    static float disabledInputFillMix() { return 0.70F; }
    static float enabledSubtleTintMix() { return 0.35F; }

    int themeRevision() const { return m_themeRevision; }

    Q_INVOKABLE static QColor desaturate(const QColor& color);
    Q_INVOKABLE static QColor subtleTint(const QColor& color, float tintRatio = 0.35F);

    Q_INVOKABLE static QColor focusColor(QObject* p);
    Q_INVOKABLE static QColor disabledText(QObject* p);
    Q_INVOKABLE static QColor disabledButtonText(QObject* p);
    Q_INVOKABLE static QColor disabledButtonFill(QObject* p);
    Q_INVOKABLE static QColor disabledButtonBorder(QObject* p);
    Q_INVOKABLE static QColor disabledInputFill(QObject* p);
    Q_INVOKABLE static QColor disabledInputBorder(QObject* p);
    Q_INVOKABLE static QColor buttonFill(QObject* p);
    Q_INVOKABLE static QColor buttonHoverFill(QObject* p);
    Q_INVOKABLE static QColor buttonPressedFill(QObject* p);
    Q_INVOKABLE static QColor buttonBorder(QObject* p);
    Q_INVOKABLE static QColor buttonHoverBorder(QObject* p);
    Q_INVOKABLE static QColor buttonPressedBorder(QObject* p);
    Q_INVOKABLE static QColor inputFill(QObject* p);
    Q_INVOKABLE static QColor inputBorder(QObject* p);
    Q_INVOKABLE static QColor inputHoverBorder(QObject* p);
    Q_INVOKABLE static QColor sliderActiveTrack(QObject* p);
    Q_INVOKABLE static QColor sliderInactiveTrack(QObject* p);
    Q_INVOKABLE static QColor sliderTrackBorder(QObject* p);
    Q_INVOKABLE static QColor sliderDisabledActiveTrack(QObject* p);
    Q_INVOKABLE static QColor sliderDisabledInactiveTrack(QObject* p);
    Q_INVOKABLE static QColor sliderDisabledTrackBorder(QObject* p);
    Q_INVOKABLE static QColor tabButtonFill(QObject* p);
    Q_INVOKABLE static QColor tabButtonHoverFill(QObject* p);
    Q_INVOKABLE static QColor tabButtonPressedFill(QObject* p);
    Q_INVOKABLE static QColor tabButtonDisabledFill(QObject* p);
    Q_INVOKABLE static QColor tabButtonUnderline(QObject* p);
    Q_INVOKABLE static QColor tabButtonDisabledUnderline(QObject* p);

signals:
    void themeRevisionChanged();

private:
    explicit ControlProperties(QObject* parent = nullptr);
    int m_themeRevision = 0;
};
