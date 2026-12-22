/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

#include "SvalPopupShape.h"

#import <QuartzCore/QuartzCore.h>

#include <vector>

// Glass views this far apart or nearer flow into one shape
// (NSGlassEffectContainerView.spacing), so a stem and its body join.
static const CGFloat kJoinSpacing = 12.0;

// The shape's rings filled even-odd, in a view `aHeight` points tall whose
// origin is its bottom left.
static CGPathRef CreateRingsPath(const nsIWidget::WindowShape& aShape,
                                 CGFloat aScale, CGFloat aHeight) {
  CGMutablePathRef path = CGPathCreateMutable();
  for (const auto& ring : aShape.mRings) {
    for (size_t i = 0; i < ring.Length(); i++) {
      const CGFloat x = ring[i].x / aScale;
      const CGFloat y = aHeight - ring[i].y / aScale;
      if (i == 0) {
        CGPathMoveToPoint(path, nullptr, x, y);
      } else {
        CGPathAddLineToPoint(path, nullptr, x, y);
      }
    }
    CGPathCloseSubpath(path);
  }
  return path;
}

// The shape's rings filled even-odd, as an autoreleased mask of `aSize` points.
static NSImage* RingsMaskImage(const nsIWidget::WindowShape& aShape,
                               CGFloat aScale, NSSize aSize) {
  std::vector<std::vector<NSPoint>> rings;
  for (const auto& ring : aShape.mRings) {
    std::vector<NSPoint> points;
    for (const auto& point : ring) {
      points.push_back(NSMakePoint(point.x / aScale, point.y / aScale));
    }
    rings.push_back(std::move(points));
  }
  return [NSImage imageWithSize:aSize
                        flipped:YES
                 drawingHandler:^BOOL(NSRect) {
                   NSBezierPath* path = [NSBezierPath bezierPath];
                   path.windingRule = NSWindingRuleEvenOdd;
                   for (const auto& ring : rings) {
                     [path moveToPoint:ring.front()];
                     for (size_t i = 1; i < ring.size(); i++) {
                       [path lineToPoint:ring[i]];
                     }
                     [path closePath];
                   }
                   [[NSColor blackColor] set];
                   [path fill];
                   return YES;
                 }];
}

// The size a backdrop was laid out for, kept on its mask.
static NSString* const kShapedSizeKey = @"svalShapedSize";

bool SvalReshapeBackdropView(NSView* aView,
                             const nsIWidget::WindowShape& aShape,
                             CGFloat aScale) {
  if (aShape.IsEmpty() || aScale <= 0) {
    return false;
  }
  // Before macOS 26 the backdrop is one effect view, which follows its
  // window's size by itself.
  if ([aView isKindOfClass:[NSVisualEffectView class]]) {
    static_cast<NSVisualEffectView*>(aView).maskImage =
        RingsMaskImage(aShape, aScale, aView.bounds.size);
    return true;
  }
  NSView* backdrop = aView.subviews.firstObject;
  CALayer* mask = backdrop.layer.mask;
  NSValue* size = [mask valueForKey:kShapedSizeKey];
  if (!size || ![mask isKindOfClass:[CAShapeLayer class]] ||
      !NSEqualSizes(size.sizeValue, backdrop.bounds.size)) {
    return false;
  }
  CGPathRef path = CreateRingsPath(aShape, aScale, backdrop.bounds.size.height);
  [CATransaction begin];
  [CATransaction setDisableActions:YES];
  static_cast<CAShapeLayer*>(mask).path = path;
  [CATransaction commit];
  CGPathRelease(path);
  return true;
}

NSView* SvalShapedBackdropView(NSRect aFrame,
                               const nsIWidget::WindowShape& aShape,
                               CGFloat aScale) {
  if (aShape.IsEmpty() || aScale <= 0) {
    return nil;
  }
  const CGFloat height = aFrame.size.height;

  if (@available(macOS 26.0, *)) {
    if (aShape.mParts.IsEmpty()) {
      return nil;
    }
    NSView* wrapper = [[NSView alloc] initWithFrame:aFrame];
    // The mask is on a view of the backdrop's own, first in the wrapper: the
    // window's content goes into the wrapper beside it, and draws its shadow
    // outside the rings.
    NSView* backdrop = [[NSView alloc] initWithFrame:wrapper.bounds];
    backdrop.autoresizingMask = NSViewWidthSizable | NSViewHeightSizable;
    // The container joins its parts in a curve of its own, which the
    // content's fill does not follow. Clipped to the rings, the glass
    // takes the content's outline, where the parts reach past it.
    if (!aShape.mRings.IsEmpty()) {
      backdrop.wantsLayer = YES;
      CAShapeLayer* mask = [CAShapeLayer layer];
      CGPathRef path = CreateRingsPath(aShape, aScale, height);
      mask.path = path;
      CGPathRelease(path);
      mask.fillRule = kCAFillRuleEvenOdd;
      [mask setValue:[NSValue valueWithSize:aFrame.size] forKey:kShapedSizeKey];
      backdrop.layer.mask = mask;
    }
    auto* container =
        [[NSGlassEffectContainerView alloc] initWithFrame:backdrop.bounds];
    container.spacing = kJoinSpacing;
    container.autoresizingMask = NSViewWidthSizable | NSViewHeightSizable;
    NSView* glass = [[NSView alloc] initWithFrame:container.bounds];
    for (const auto& part : aShape.mParts) {
      // The view's origin is its bottom left; the shape's is its top left.
      const CGFloat x = part.mRect.x / aScale;
      const CGFloat y = part.mRect.y / aScale;
      const CGFloat w = part.mRect.width / aScale;
      const CGFloat h = part.mRect.height / aScale;
      auto* piece = [[NSGlassEffectView alloc]
          initWithFrame:NSMakeRect(x, height - y - h, w, h)];
      piece.cornerRadius = part.mRadius / aScale;
      [glass addSubview:piece];
      [piece release];
    }
    container.contentView = glass;
    [glass release];
    [backdrop addSubview:container];
    [container release];
    [wrapper addSubview:backdrop];
    [backdrop release];
    return wrapper;
  }

  auto* effectView = [[NSVisualEffectView alloc] initWithFrame:aFrame];
  effectView.material = NSVisualEffectMaterialMenu;
  // A menu's window is never key, so its vibrancy is told to look active.
  effectView.state = NSVisualEffectStateActive;
  effectView.blendingMode = NSVisualEffectBlendingModeBehindWindow;
  effectView.maskImage = RingsMaskImage(aShape, aScale, aFrame.size);
  return effectView;
}
