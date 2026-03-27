THEOS=/home/runner/theos
include $(THEOS)/makefiles/common.mk

TWEAK_NAME = HideJB
HideJB_FILES = Tweak.xm FloatingPanel.xm
HideJB_FRAMEWORKS = UIKit Foundation CoreFoundation Security IOKit
HideJB_PRIVATE_FRAMEWORKS =
HideJB_CFLAGS = -fobjc-arc -Wno-unused-variable -Wno-unused-function -fno-modules
HideJB_LDFLAGS = -lz

ARCHS = arm64 arm64e
TARGET = iphone:clang:14.5:14.0

include $(THEOS)/makefiles/tweak.mk

after-install::
	install.exec "killall -9 SpringBoard"
