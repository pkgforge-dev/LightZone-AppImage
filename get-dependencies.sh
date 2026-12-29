#!/bin/sh

set -eu

ARCH=$(uname -m)

echo "Installing package dependencies..."
echo "---------------------------------------------------------------"
pacman -Syu --noconfirm \
	autoconf           \
	gcc                \
	git                \
	hicolor-icon-theme \
	jdk25-openjdk      \
	lcms2              \
	lensfun            \
	libjpeg-turbo      \
	libraw             \
	libtiff            \
	libx11             \
	libxext            \
	libxrender         \
	libxtst            \
	make               \
	pkgconf

# Comment this out if you need an AUR package
#make-aur-package lightzone

# If the application needs to be manually built that has to be done down here
echo "Building LightZone..."
echo "---------------------------------------------------------------"
git clone https://github.com/ktgw0316/LightZone.git ./lightzone && (
	cd ./lightzone

	git fetch --tags origin
	TAG=$(git tag --sort=-v:refname | grep -vi 'rc\|preview\|alpha\|beta' | head -1)
	git checkout "$TAG"

	MAKEFLAGS="-j1" JAVA_HOME=/usr/lib/jvm/default ./gradlew jpackageImage -x test
	echo "${TAG#v}" > ~/version

	mkdir -p /usr/lib/lightzone /usr/share/java/lightzone /usr/share/applications
	cp -v lightcrafts/build/resources/main/native/dcraw_lz /usr/bin/dcraw_lz
	cp -v lightcrafts/build/resources/main/native/*.so /usr/lib/lightzone
	cp -v linux/products/lightzone /usr/bin/lightzone
	cp -v linux/build/jpackage/lightzone/lib/app/*.jar /usr/share/java/lightzone
	cp -v linux/products/lightzone.desktop /usr/share/applications
	cp -a linux/icons/. /usr/share/icons/
	chmod +x /usr/bin/lightzone /usr/bin/dcraw_lz
)

# remove jdk packages
pacman -R --noconfirm jdk25-openjdk
pacman -S --noconfirm jre25-openjdk

echo "Installing debloated packages..."
echo "---------------------------------------------------------------"
get-debloated-pkgs --add-common --prefer-nano

# if you also have to make nightly releases check for DEVEL_RELEASE = 1
#
# if [ "${DEVEL_RELEASE-}" = 1 ]; then
# 	nightly build steps
# else
# 	regular build steps
# fi
