THEOS_PACKAGE_SCHEME = rootless
ARCHS = arm64
TARGET := iphone:clang:16.5:15.0

include $(THEOS)/makefiles/common.mk

BUNDLE_NAME = XBoostPrefs

XBoostPrefs_FILES = XBoostPrefsRootListController.m
XBoostPrefs_FRAMEWORKS = UIKit Foundation
XBoostPrefs_PRIVATE_FRAMEWORKS = Preferences
XBoostPrefs_INSTALL_PATH = /Library/PreferenceBundles
XBoostPrefs_CFLAGS = -fobjc-arc -Wno-deprecated-declarations

include $(THEOS_MAKE_PATH)/bundle.mk

internal-stage::
	$(ECHO_NOTHING)mkdir -p $(THEOS_STAGING_DIR)/Library/PreferenceLoader/Preferences$(ECHO_END)
	$(ECHO_NOTHING)cp entry.plist $(THEOS_STAGING_DIR)/Library/PreferenceLoader/Preferences/XBoostPrefs.plist$(ECHO_END)
