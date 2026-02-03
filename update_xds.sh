#!/bin/bash

# Define variables
EXTRA_DIR="/usr/local/science/xds/extra"
MAIN_DIR="/usr/local/science/xds"
EXTRA_ARCHIVE_URL="https://wiki.uni-konstanz.de/pub/linux_bin/xds_extra_linux.tar"
#MAIN_ARCHIVE_URL="https://xds.mr.mpg.de/XDS-INTEL64_Linux_x86_64.tar.gz"
MAIN_ARCHIVE_URL="https://xds.mr.mpg.de/XDS-gfortran_Linux_x86_64.tar.gz"
MAIN_ARCHIVE_DIR="XDS-gfortran_Linux_x86_64"

VIEWER_URL="https://wiki.uni-konstanz.de/pub/linux_bin/XDS-viewer"

# Ensure the directories exist
if [ ! -d "$EXTRA_DIR" ] || [ ! -d "$MAIN_DIR" ]; then
  echo "Error: Target directories $EXTRA_DIR or $MAIN_DIR do not exist."
  exit 1
fi

# Create backups of the current folders
EXTRA_BACKUP="/usr/local/science/xds/extra_backup_$(date +%Y%m%d%H%M%S)"
MAIN_BACKUP="/usr/local/science/xds/main_backup_$(date +%Y%m%d%H%M%S)"
echo "Creating backups..."
cp -r "$EXTRA_DIR" "$EXTRA_BACKUP"
cp -r "$MAIN_DIR" "$MAIN_BACKUP"

# Create temporary directories for updates
TEMP_EXTRA=$(mktemp -d)
TEMP_MAIN=$(mktemp -d)

if [ ! -d "$TEMP_EXTRA" ] || [ ! -d "$TEMP_MAIN" ]; then
  echo "Error: Failed to create temporary directories."
  exit 1
fi

# Update the "extra" folder
echo "Updating the 'extra' folder..."
cd "$TEMP_EXTRA" || exit
wget -qO- "$EXTRA_ARCHIVE_URL" | tar xjvf -
if [ $? -ne 0 ]; then
  echo "Error: Failed to download or extract the 'extra' archive."
  rm -rf "$TEMP_EXTRA"
  exit 1
fi
rm -rf "$EXTRA_DIR"/* # Clear the target directory
cp -r ./* "$EXTRA_DIR"

# Update the main folder
echo "Updating the main folder..."
cd "$TEMP_MAIN" || exit
wget --no-check-certificate -qO- "$MAIN_ARCHIVE_URL" | tar xzvf -
if [ $? -ne 0 ]; then
  echo "Error: Failed to download or extract the main archive."
  rm -rf "$TEMP_MAIN"
  exit 1
fi

# Extract main files and copy to $MAIN_DIR
if [ -d "$MAIN_ARCHIVE_DIR" ]; then
  cd "$MAIN_ARCHIVE_DIR" || exit
  for FILE in 2cbf merge2cbf forkxds xscale xscale_par pix2lab mintegrate_par geocorr \
              mintegrate xdsconv cellparm xds rezel mcolspot xds_par; do
    if [ -f "$FILE" ]; then
      cp -p "$FILE" "$MAIN_DIR"
    fi
  done
else
  echo "Error: Extracted directory $MAIN_ARCHIVE_DIR not found."
  rm -rf "$TEMP_MAIN"
  exit 1
fi

# Download and update the xds-viewer directly in the "extra" folder
echo "Downloading and updating xds-viewer in the 'extra' folder..."
wget -O "$EXTRA_DIR/XDS-viewer" "$VIEWER_URL"
if [ $? -ne 0 ]; then
  echo "Error: Failed to download the XDS-viewer."
  exit 1
fi
chmod 755 "$EXTRA_DIR/XDS-viewer"

# Clean up temporary files
echo "Cleaning up temporary files..."
rm -rf "$TEMP_EXTRA" "$TEMP_MAIN"

echo "Update complete. The 'extra', main, and xds-viewer have been successfully updated."
