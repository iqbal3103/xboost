THEOS_PACKAGE_SCHEME = rootless
ARCHS = arm64
TARGET := iphone:clang:latest:15.0

include $(THEOS)/makefiles/common.mk

BUNDLE_NAME = XBoostPrefs

XBoostPrefs_FILES = XBoostPrefsRootListController.m
XBoostPrefs_FRAMEWORKS = UIKit Foundation
XBoostPrefs_PRIVATE_FRAMEWORKS = Preferences
XBoostPrefs_INSTALL_PATH = /Library/PreferenceBundles
XBoostPrefs_CFLAGS = -fobjc-arc -Wno-deprecated-declarations

include $(THEOS_MAKE_PATH)/bundle.mk
