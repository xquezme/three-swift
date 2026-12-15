#import <Foundation/Foundation.h>
#import <AppKit/AppKit.h>
@import ThreeObjC;

static TSWScene *BuildScene(TSWMesh **outMesh) {
    TSWScene *scene = [[TSWScene alloc] init];
    [scene setBackgroundHex:0x101018];

    TSWBoxGeometry *boxGeometry = [[TSWBoxGeometry alloc] initWithWidth:1.4 height:1.4 depth:1.4];
    TSWMeshStandardMaterial *boxMaterial = [[TSWMeshStandardMaterial alloc] initWithColorHex:0x33ccff metalness:0.25 roughness:0.32];
    TSWMesh *box = [[TSWMesh alloc] initWithGeometry:boxGeometry material:boxMaterial];
    [box setPositionX:0 y:0 z:0];
    [box setRotationX:24 y:32 z:0];
    [scene addChild:box];
    if (outMesh) *outMesh = box;

    TSWSphereGeometry *sphereGeometry = [[TSWSphereGeometry alloc] initWithRadius:0.42 widthSegments:24 heightSegments:16];
    TSWMeshStandardMaterial *sphereMaterial = [[TSWMeshStandardMaterial alloc] initWithColorHex:0xffb347 metalness:0.1 roughness:0.4];
    TSWMesh *sphere = [[TSWMesh alloc] initWithGeometry:sphereGeometry material:sphereMaterial];
    [sphere setPositionX:1.35 y:0.35 z:0.2];
    [scene addChild:sphere];

    TSWAmbientLight *ambient = [[TSWAmbientLight alloc] initWithColorHex:0xffffff intensity:0.35];
    [scene addChild:ambient];
    TSWDirectionalLight *key = [[TSWDirectionalLight alloc] initWithColorHex:0xfff1df intensity:3.2];
    [key setPositionX:3.5 y:5.0 z:4.0];
    [scene addChild:key];
    TSWPointLight *fill = [[TSWPointLight alloc] initWithColorHex:0x7fb2ff intensity:24 distance:12 decay:2];
    [fill setPositionX:-3.0 y:1.5 z:2.5];
    [scene addChild:fill];
    return scene;
}

static TSWPerspectiveCamera *BuildCamera(void) {
    TSWPerspectiveCamera *camera = [[TSWPerspectiveCamera alloc] initWithFov:42 aspect:(16.0 / 10.0) near:0.1 far:100];
    [camera setPositionX:0 y:1.35 z:5.2];
    [camera lookAtX:0 y:0.1 z:0];
    return camera;
}

@interface ObjCShowcaseDelegate : NSObject <NSApplicationDelegate>
@property (nonatomic, strong) NSWindow *window;
@property (nonatomic, strong) TSWMetalHost *host;
@property (nonatomic, strong) TSWMesh *mesh;
@end

@implementation ObjCShowcaseDelegate

- (void)applicationDidFinishLaunching:(NSNotification *)notification {
    TSWMesh *mesh = nil;
    TSWScene *scene = BuildScene(&mesh);
    TSWPerspectiveCamera *camera = BuildCamera();
    self.mesh = mesh;

    NSRect frame = NSMakeRect(0, 0, 960, 600);
    NSWindowStyleMask style = NSWindowStyleMaskTitled | NSWindowStyleMaskClosable | NSWindowStyleMaskMiniaturizable | NSWindowStyleMaskResizable;
    NSWindow *window = [[NSWindow alloc] initWithContentRect:frame styleMask:style backing:NSBackingStoreBuffered defer:NO];
    window.title = @"ThreeSwift Objective-C Showcase";

    TSWMetalHost *host = [[TSWMetalHost alloc] initWithFrame:frame];
    if (host.errorDescription) {
        NSLog(@"%@", host.errorDescription);
        [NSApp terminate:nil];
        return;
    }
    window.contentView = (NSView *)host.metalView;
    [host setScene:scene];
    [host setCamera:camera];
    TSWMesh *animatedMesh = mesh;
    host.onFrame = ^(double time) {
        [animatedMesh setRotationX:24.0 y:(float)(time * 28.0) z:0.0];
    };
    [host start];
    [window center];
    [window makeKeyAndOrderFront:nil];
    [NSApp activateIgnoringOtherApps:YES];
    self.window = window;
    self.host = host;
}

- (void)applicationWillTerminate:(NSNotification *)notification {
    [self.host dispose];
}

- (BOOL)applicationShouldTerminateAfterLastWindowClosed:(NSApplication *)sender {
    return YES;
}

@end

int main(int argc, const char *argv[]) {
    @autoreleasepool {
        if (argc >= 3 && strcmp(argv[1], "--render") == 0) {
            TSWMesh *mesh = nil;
            TSWScene *scene = BuildScene(&mesh);
            TSWPerspectiveCamera *camera = BuildCamera();
            TSWOffscreenRenderer *renderer = [[TSWOffscreenRenderer alloc] initWithWidth:960 height:600];
            if (renderer.errorDescription) {
                fprintf(stderr, "%s\n", renderer.errorDescription.UTF8String);
                return 1;
            }
            NSString *path = [NSString stringWithUTF8String:argv[2]];
            if (![renderer renderPNGScene:scene camera:camera toPath:path]) {
                fprintf(stderr, "%s\n", renderer.errorDescription ? renderer.errorDescription.UTF8String : "render failed");
                return 1;
            }
            printf("Rendered %s\n", path.UTF8String);
            return 0;
        }
        NSApplication *app = [NSApplication sharedApplication];
        ObjCShowcaseDelegate *delegate = [[ObjCShowcaseDelegate alloc] init];
        app.delegate = delegate;
        [app setActivationPolicy:NSApplicationActivationPolicyRegular];
        [app run];
    }
    return 0;
}
