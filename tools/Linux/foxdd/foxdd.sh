#!/bin/bash

# =========================================================================
# forensics.sh - Acquisition and verification of forensic images with dd
#
# Menu: 1) New acquisition 2) Check hash 3) Exit
#
# Execute as root: sudo ./foxdd.sh
#
# Remember to give the file execute permission (chmod +x foxdd.sh)
#
# Realized by martinmorente-dev alias XOF
#===========================================================================

# FOXHOUND // TACTICAL COLOR PALETTE
OLIVE='\e[38;5;142m' # Military olive
GREEN='\e[38;5;70m'  # Tactical green
GRAY='\e[38;5;245m'  # Steel gray
RED='\e[38;5;160m'   # Alert red
WHITE='\e[97m'       # White
NC='\e[0m'           # Reset

ok() { echo -e "${GREEN}[+] $*${NC}"; }
err() { echo -e "${RED}[!] $*${NC}"; }
info() { echo -e "${OLIVE}[*] $*${NC}"; }
warning() { echo -e "${GRAY}[WARNING] $*${NC}"; }

# Check if it is executed with the right privileges
if [[ $EUID -ne 0 ]]; then
  err "This script needs to be executed as root (sudo ./forensics.sh)"
  exit 1
fi

# Check if the necessary commands are in the system
for cmd in dd blockdev lsblk mount umount findmnt md5sum sha1sum sha256sum gzip awk; do
  command -v "$cmd" >/dev/null 2>&1 || {
    err "Command: $cmd not found"
    exit 1
  }
done

# ----------------------------- Auxiliary functions -----------------------------

# Returns in DEV the device introduced. Only accepts /dev/<disk>
ask_device() {
  local msg="$1" entry

  while true; do
    echo
    lsblk -o NAME,SIZE,TYPE,FSTYPE,MOUNTPOINT,MODEL
    echo
    read -rp "$msg (format /dev/disk, ex. /dev/sdb): " entry
    if [[ ! "$entry" =~ ^/dev/[A-Za-z0-9]+$ ]]; then
      err "Format not valid. Only /dev/disk is accepted (without partitions & extra routes)."
      continue
    fi
    if [[ ! -b "$entry" ]]; then
      err "$entry does not exist or it's not a block device."
      continue
    fi
    if [[ "$(lsblk -dn -o TYPE "$entry")" != "disk" ]]; then
      err "$entry is not a complete disk (it seems to be a partition)."
      continue
    fi
    DEV="$entry"
    return 0
  done
}

# Lists the partitions of a disk (one per line)
list_partitions() {
  lsblk -lnp -o NAME,TYPE "$1" | awk '$2=="part"{print $1}'
}

# Applies blockdev --setrw / --setro to the main disk and all its partitions
apply_blockdev() {
  local mode="$1" disk="$2" d
  local -a parts
  mapfile -t parts < <(list_partitions "$disk")

  if [[ ${#parts[@]} -eq 0 ]]; then
    info "$disk does not have partitions."
  else
    info "$disk has ${#parts[@]} partition(s): ${parts[*]}"
  fi

  for d in "$disk" "${parts[@]}"; do
    [[ -z "$d" ]] && continue
    if blockdev "--$mode" "$d"; then
      ok "blockdev --$mode $d"
    else
      err "It could not apply blockdev --$mode to $d"
      return 1
    fi
  done
  return 0
}

# Asks the hash type and leaves the command in HASH_CMD and the name in HASH_NAME
ask_type_hash() {
  echo
  echo -e "${OLIVE}Hash type:${NC}"
  echo " 1) md5"
  echo " 2) sha1"
  echo " 3) sha256 (default)"
  read -rp "$(echo -e "${OLIVE}Choose [3]: ${NC}")" op
  case "$op" in
  1) HASH_NAME="md5" ;;
  2) HASH_NAME="sha1" ;;
  *) HASH_NAME="sha256" ;;
  esac
  HASH_CMD="${HASH_NAME}sum"
}

# Hash of a device or a normal file
calculate_hash() {
  "$HASH_CMD" "$1" | awk '{print $1}'
}

# Hash of the content of a .gz file (already decompressed)
calculate_hash_gz() {
  gzip -dc "$1" | "$HASH_CMD" | awk '{print $1}'
}

# ----------------------------- 1) NEW ACQUISITION -----------------------------
new_acquisition() {
  echo
  echo -e "${GREEN}================== ${OLIVE}NEW ACQUISITION${GREEN} ==================${NC}"

  # --- Target device (where the acquisition is saved)
  ask_device "TARGET device where the acquisition is saved"
  DEST_DEV="$DEV"

  apply_blockdev setrw "$DEST_DEV" || return

  # --- Select the partition / device to mount
  local -a parts
  mapfile -t parts < <(list_partitions "$DEST_DEV")
  local TO_MOUNT="$DEST_DEV"

  if [[ ${#parts[@]} -gt 0 ]]; then
    echo
    echo "Partitions available in $DEST_DEV:"
    local i=1 p n
    for p in "${parts[@]}"; do
      echo " $i) $p ($(lsblk -dn -o SIZE,FSTYPE "$p" | xargs))"
      ((i++))
    done
    while true; do
      read -rp "What partition do you want to mount? [1-${#parts[@]}]: " n
      if [[ "$n" =~ ^[0-9]+$ ]] && ((n >= 1 && n <= ${#parts[@]})); then
        TO_MOUNT="${parts[$((n - 1))]}"
        break
      fi
      err "Invalid option."
    done
  fi

  # --- Mount folder
  echo
  read -rp "Route where you want to mount (ex. /mnt/evidence): " POINT
  if [[ -z "$POINT" ]]; then
    err "Empty route"
    return
  fi
  if ! mkdir -p "$POINT"; then
    err "The folder $POINT could not be created"
    return
  fi
  ok "Folder created/existent: $POINT"

  if findmnt -rn "$POINT" >/dev/null 2>&1; then
    warning "$POINT already has something mounted. Aborting to prevent conflicts"
    return
  fi
  if findmnt -rn -S "$TO_MOUNT" >/dev/null 2>&1; then
    warning "$TO_MOUNT is mounted in another location, it will be unmounted first"
    umount "$TO_MOUNT" || {
      err "$TO_MOUNT could not be unmounted"
      return
    }
  fi
  if ! mount -o rw "$TO_MOUNT" "$POINT"; then
    err "$TO_MOUNT could not be mounted in $POINT (does it have a filesystem?)"
    return
  fi
  ok "$TO_MOUNT mounted in $POINT (read/write)"

  # --- Origin device
  ask_device "ORIGIN device of the data"
  ORIG_DEV="$DEV"

  if [[ "$ORIG_DEV" == "$DEST_DEV" ]]; then
    err "The origin and the target can't be the same"
    umount "$POINT"
    return
  fi

  # Good forensic practice: the origin is protected against writing
  warning "The origin is protected against writing (blockdev --setro)."
  apply_blockdev setro "$ORIG_DEV" || {
    umount "$POINT"
    return
  }

  # --- Acquisition options
  ask_type_hash

  read -rp "Compress the image with gzip? (Y/N): " comp
  [[ "$comp" =~ ^[yY]$ ]] && COMPRESS=1 || COMPRESS=0

  read -rp "Name of the forensic file (without extension): " NAME
  NAME="${NAME//[^A-Za-z0-9._-]/_}"
  if [[ -z "$NAME" ]]; then
    err "Invalid name."
    umount "$POINT"
    return
  fi

  read -rp "Block size for dd [512 = exact hash with read errors] (default 512): " BS
  BS="${BS:-512}"

  if [[ $COMPRESS -eq 1 ]]; then
    IMAGE="$POINT/$NAME.dd.gz"
  else
    IMAGE="$POINT/$NAME.dd"
  fi
  TXT="$POINT/$NAME.hash.txt"

  # --- Origin hash BEFORE the clone
  info "Calculating hash $HASH_NAME of $ORIG_DEV (it can take long)..."
  HASH_ORIG="$(calculate_hash "$ORIG_DEV")"
  ok "Origin hash: $HASH_ORIG"

  {
    echo "FORENSIC ACQUISITION"
    echo "Start date     : $(date '+%Y-%m-%d %H:%M:%S')"
    echo "Examiner       : ${SUDO_USER:-$USER}"
    echo "Origin device  : $ORIG_DEV"
    echo "Model          : $(lsblk -dn -o MODEL "$ORIG_DEV" | xargs)"
    echo "Size           : $(blockdev --getsize64 "$ORIG_DEV") bytes"
    echo "Image file     : $IMAGE"
    echo "Compression    : $([[ $COMPRESS -eq 1 ]] && echo gzip || echo no)"
    echo "Block size     : $BS"
    echo "Hash algorithm : $HASH_NAME"
    echo "Origin hash    : $HASH_ORIG"
  } >"$TXT"
  ok "Origin hash saved in $TXT"

  # --- DD
  info "Starting the copy with dd..."
  if [[ $COMPRESS -eq 1 ]]; then
    dd if="$ORIG_DEV" bs="$BS" conv=noerror,sync status=progress | gzip -c >"$IMAGE"
    RC=${PIPESTATUS[0]}
  else
    dd if="$ORIG_DEV" of="$IMAGE" bs="$BS" conv=noerror,sync status=progress
    RC=$?
  fi
  sync

  if [[ $RC -ne 0 ]]; then
    err "dd finished with errors (code $RC)."
    echo "dd result      : ERROR (code $RC)" >>"$TXT"
    umount "$POINT"
    return
  fi
  ok "Copy finished: $IMAGE"

  # --- Image verification
  info "Calculating the hash of the generated image..."
  if [[ $COMPRESS -eq 1 ]]; then
    HASH_IMG="$(calculate_hash_gz "$IMAGE")"
  else
    HASH_IMG="$(calculate_hash "$IMAGE")"
  fi

  {
    echo "Image hash     : $HASH_IMG"
    echo "End date       : $(date '+%Y-%m-%d %H:%M:%S')"
  } >>"$TXT"

  if [[ "$HASH_ORIG" == "$HASH_IMG" ]]; then
    ok "The hashes are equal. Acquisition verified"
    echo "Verification   : OK (hashes equal)" >>"$TXT"
  else
    err "The hashes do not match. The image is not reliable"
    echo "Verification   : ERROR (different hashes)" >>"$TXT"
  fi

  echo
  read -rp "Unmount $POINT now? (Y/N): " um
  if [[ ! "$um" =~ ^[nN]$ ]]; then
    sync && umount "$POINT" && ok "Unmounted $POINT"
  fi
}

# ----------------------------- 2) CHECK HASH -----------------------------
check_hash() {
  echo
  echo -e "${GREEN}================== ${OLIVE}HASH VERIFICATION${GREEN} ==================${NC}"

  local image
  while true; do
    read -rp "Location of the forensic image (complete route): " image
    [[ -f "$image" ]] && break
    err "The file does not exist."
  done

  ask_device "ORIGIN device to check"
  local orig="$DEV"

  ask_type_hash

  info "Calculating hash $HASH_NAME of the image..."
  local h_img
  if [[ "$image" == *.gz ]]; then
    h_img="$(calculate_hash_gz "$image")"
  else
    h_img="$(calculate_hash "$image")"
  fi
  echo "Image hash : $h_img"

  info "Calculating hash $HASH_NAME of $orig..."
  local h_dev
  h_dev="$(calculate_hash "$orig")"
  echo "Disk hash  : $h_dev"

  echo
  if [[ "$h_img" == "$h_dev" ]]; then
    ok "The hashes match."
  else
    err "The hashes are DIFFERENT."
  fi
}

# ----------------------------- MAIN MENU -----------------------------
while true; do
  echo
  echo -e "${GREEN}============================================================${NC}"
  echo -e "${OLIVE}   ███████╗ ██████╗ ██╗  ██╗██████╗ $██████╗ {NC}"
  echo -e "${OLIVE}   ██╔════╝██╔═══██╗╚██╗██╔╝██╔══██╗$██╔══██╗{NC}"
  echo -e "${OLIVE}   █████╗  ██║   ██║ ╚███╔╝ ██║  ██║$██║  ██║{NC}"
  echo -e "${OLIVE}   ██╔══╝  ██║   ██║ ██╔██╗ ██║  ██║$██║  ██║{NC}"
  echo -e "${OLIVE}   ██║     ╚██████╔╝██╔╝ ██╗██████╔╝$██████╔╝{NC}"
  echo -e "${OLIVE}   ╚═╝      ╚═════╝ ╚═╝  ╚═╝╚═════╝ $╚═════╝ {NC}"
  echo -e "${GREEN}============================================================${NC}"
  echo -e "${GRAY}                 FORENSIC DIVISION${NC}"
  echo -e "${GRAY}               DISK ACQUISITION SYSTEM${NC}"
  echo -e "${GREEN}------------------------------------------------------------${NC}"
  echo
  echo -e "  ${OLIVE}[1]${NC} New acquisition"
  echo -e "  ${OLIVE}[2]${NC} Verify image against disk"
  echo -e "  ${RED}[3]${NC} Exit"
  echo
  echo -e "${GREEN}------------------------------------------------------------${NC}"
  echo -ne "${OLIVE}  FOXDD ${GRAY}>> ${NC}"
  read -r OPC
  case "$OPC" in
  1) new_acquisition ;;
  2) check_hash ;;
  3)
    echo -e "${GRAY}[*] Terminating FOXDD...${NC}"
    exit 0
    ;;
  *) err "Invalid option. Try again." ;;
  esac
done
