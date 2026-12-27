TARGET := iphone:clang:latest:15.0
ARCHS = arm64 arm64e
include $(THEOS)/makefiles/common.mk
TWEAK_NAME = MeituanGlass
MeituanGlass_FILES = Tweak.xm
MeituanGlass_CFLAGS = -fobjc-arc
MeituanGlass_FRAMEWORKS = UIKit
include $(THEOS_MAKE_PATH)/tweak.mk
