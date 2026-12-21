#ifndef WINDOWHELPER_H
#define WINDOWHELPER_H

#include "common.h"
#include "lithcore_export.h"

#include <QQuickWindow>

class WindowHelper;

class LITHCORE_EXPORT WindowHelper : public QObject {
    Q_OBJECT
    QML_ELEMENT
    QML_SINGLETON
    PROPERTY_READONLY_PRIVATESETTER(bool, darkTheme, false)
    PROPERTY_READONLY_PRIVATESETTER(bool, useBlack, false)
    Q_PROPERTY(bool lightTheme READ lightThemeGet NOTIFY darkThemeChanged)
    Q_PROPERTY(ColorTheme currentTheme READ currentTheme NOTIFY darkThemeChanged)
    Q_PROPERTY(QString currentThemeName READ currentThemeName NOTIFY darkThemeChanged)
    PROPERTY_READONLY_PRIVATESETTER(bool, landscapeMode, false)
public:
    static WindowHelper* instance();
    static WindowHelper* create(QQmlEngine* qmlEngine, QJSEngine* jsEngine) {
        Q_UNUSED(qmlEngine);
        Q_UNUSED(jsEngine);
        return instance();
    }

    bool lightThemeGet() const {
        return !darkThemeGet();
    }
    const ColorTheme& currentTheme() const;
    const ColorTheme& inverseTheme() const;
    QString currentThemeName() const;

public slots:
    void connectToWindow(QQuickWindow* window);

private slots:
    void init();
    void prepareToChangeScheme();
    void changeScheme();
    void handleWindowChange();

signals:
    void themeChanged();

private:
    explicit WindowHelper();
    void detectSystemDarkStyle();

    QPointer<QQuickWindow> m_window = nullptr;
    QTimer* m_changeSchemeTimer = nullptr;
    bool m_systemPrefersDarkStyle = false;
    bool m_highContrast = false;
};

#endif  // WINDOWHELPER_H
