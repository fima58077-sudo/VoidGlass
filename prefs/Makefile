TARGET := iphone:clang:latest:15.0
ARCHS = arm64 arm64e

include $(THEOS)/makefiles/common.mk

BUNDLE_NAME = VoidGlassPrefs
VoidGlassPrefs_FILES = VGRootListController.m
VoidGlassPrefs_FRAMEWORKS = UIKit PhotosUI
VoidGlassPrefs_LDFLAGS = -undefined dynamic_lookup
VoidGlassPrefs_INSTALL_PATH = /Library/PreferenceBundles
VoidGlassPrefs_CFLAGS = -fobjc-arc

include $(THEOS_MAKE_PATH)/bundle.mk
