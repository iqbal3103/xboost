THEOS_PACKAGE_SCHEME = rootless
ARCHS = arm64
TARGET := iphone:clang:latest:15.0

include $(THEOS)/makefiles/common.mk

TWEAK_NAME = XBoost

XBoost_FILES = Tweak.xm
XBoost_CFLAGS = -fobjc-arc -Wno-deprecated-declarations
XBoost_FRAMEWORKS = UIKit Foundation QuartzCore

include $(THEOS_MAKE_PATH)/tweak.mk

SUBPROJECTS += xboostprefs
include $(THEOS_MAKE_PATH)/aggregate.mk
