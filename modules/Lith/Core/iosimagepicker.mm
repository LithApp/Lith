#include "uploader.h"

#include <QGuiApplication>
#include <QPointer>
#include <QWindow>

#import <PhotosUI/PhotosUI.h>
#import <UIKit/UIKit.h>
#import <objc/runtime.h>

@interface LithImagePickerDelegate : NSObject <PHPickerViewControllerDelegate> {
@public
    QPointer<Uploader> uploader;
}
@end

@implementation LithImagePickerDelegate
- (void)picker:(PHPickerViewController*)picker didFinishPicking:(NSArray<PHPickerResult*>*)results {
    const QPointer<Uploader> target = uploader;
    NSItemProvider* provider = results.firstObject.itemProvider;
    [picker dismissViewControllerAnimated:YES completion:^{
        if (!target) {
            return;
        }
        if (!provider) {
            target->workingSet(false);
            return;
        }
        if (![provider canLoadObjectOfClass:UIImage.class]) {
            target->workingSet(false);
            emit target->error(QStringLiteral("The selected photo could not be loaded"));
            return;
        }
        [provider loadObjectOfClass:UIImage.class completionHandler:^(id<NSItemProviderReading> object, NSError* error) {
            UIImage* image = [object isKindOfClass:UIImage.class] ? (UIImage*)object : nil;
            NSData* data = nil;
            if (image) {
                UIGraphicsImageRendererFormat* format = [UIGraphicsImageRendererFormat defaultFormat];
                format.scale = 1;
                CGSize size = CGSizeMake(image.size.width * image.scale, image.size.height * image.scale);
                const CGFloat scale = MIN(1.0, 2500.0 / MAX(size.width, size.height));
                size = CGSizeMake(size.width * scale, size.height * scale);
                UIGraphicsImageRenderer* renderer = [[UIGraphicsImageRenderer alloc] initWithSize:size format:format];
                UIImage* normalized = [renderer imageWithActions:^(UIGraphicsImageRendererContext* context) {
                    [image drawInRect:CGRectMake(0, 0, size.width, size.height)];
                }];
                data = UIImagePNGRepresentation(normalized);
            }
            const QImage selectedImage = data
                ? QImage::fromData(static_cast<const uchar*>(data.bytes), static_cast<int>(data.length), "PNG")
                : QImage();
            const QString message = error ? QString::fromNSString(error.localizedDescription)
                                          : QStringLiteral("The selected photo could not be loaded");
            dispatch_async(dispatch_get_main_queue(), ^{
                if (!target) {
                    return;
                }
                target->workingSet(false);
                if (selectedImage.isNull()) {
                    emit target->error(message);
                } else {
                    target->uploadBinary(selectedImage);
                }
            });
        }];
    }];
}
@end

void Uploader::pickImage() {
    if (workingGet()) {
        return;
    }
    QWindow* window = QGuiApplication::focusWindow();
    UIView* view = window ? (__bridge UIView*)reinterpret_cast<void*>(window->winId()) : nil;
    UIViewController* controller = view.window.rootViewController;
    while (controller.presentedViewController) {
        controller = controller.presentedViewController;
    }
    if (!controller) {
        emit error(QStringLiteral("Could not present the photo picker"));
        return;
    }

    PHPickerConfiguration* configuration = [[PHPickerConfiguration alloc] init];
    configuration.filter = PHPickerFilter.imagesFilter;
    configuration.selectionLimit = 1;
    PHPickerViewController* picker = [[PHPickerViewController alloc] initWithConfiguration:configuration];
    LithImagePickerDelegate* delegate = [[LithImagePickerDelegate alloc] init];
    delegate->uploader = this;
    picker.delegate = delegate;
    objc_setAssociatedObject(picker, @selector(picker:didFinishPicking:), delegate, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    workingSet(true);
    [controller presentViewController:picker animated:YES completion:nil];
}