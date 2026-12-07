#!/bin/bash

# 输出路径只由 -d 和 -n 决定，不从 URL 推断文件名。
# 该路径上已有的普通文件就是上一次的下载，curl -C - 按它的字节数续传。
# -r N 是总尝试次数。-r 0 表示只下载一次。
MAX_RETRIES=0
DOWNLOAD_DIR="$HOME/Downloads"
FILE_NAME=""

usage() {
    echo "Usage: $0 [-d dir] [-n name] [-r attempts] URL"
    echo "  -d dir       directory for the file (default: \$HOME/Downloads)"
    echo "  -n name      file name to save as (required)"
    echo "  -r attempts  total attempts; 0 tries once (default: 0)"
    exit 1
}

require_value() {
    local flag="$1"
    local value="$2"
    if [ -z "$value" ] || [ "${value#-}" != "$value" ]; then
        echo "Error: $flag requires a value."
        usage
    fi
}

# 选项可以写在 URL 前面或后面。同一选项出现多次时，以后面的为准。
args=()
while [ "$#" -gt 0 ]; do
    case "$1" in
        -d)
            require_value -d "${2-}"
            DOWNLOAD_DIR=$2
            shift 2
            ;;
        -n)
            require_value -n "${2-}"
            FILE_NAME=$2
            shift 2
            ;;
        -r)
            require_value -r "${2-}"
            if ! [[ "$2" =~ ^[0-9]+$ ]]; then
                echo "Error: -r option requires a numeric argument."
                exit 1
            fi
            MAX_RETRIES=$2
            shift 2
            ;;
        --)
            shift
            args+=("$@")
            break
            ;;
        -*)
            echo "Error: unrecognized option: $1"
            usage
            ;;
        *)
            args+=("$1")
            shift
            ;;
    esac
done

if [ "${#args[@]}" -ne 1 ]; then
    echo "Error: exactly one URL is required."
    usage
fi

if [ -z "$FILE_NAME" ]; then
    echo "Error: -n is required."
    usage
fi

case "$FILE_NAME" in
    */* | '.' | '..')
        echo "Error: -n must be a file name, not a path."
        exit 1
        ;;
esac

DOWNLOAD_URL="${args[0]}"

if ! mkdir -p "$DOWNLOAD_DIR"; then
    echo "Error: cannot create $DOWNLOAD_DIR"
    exit 1
fi

FILE_PATH="$DOWNLOAD_DIR/$FILE_NAME"

if [ -e "$FILE_PATH" ] && [ ! -f "$FILE_PATH" ]; then
    echo "Error: $FILE_PATH exists and is not a regular file."
    exit 1
fi

if [ -f "$FILE_PATH" ]; then
    existing_bytes=$(wc -c < "$FILE_PATH" | tr -d '[:space:]')
    echo "Using existing file: $FILE_PATH ($existing_bytes bytes)"
fi

# 服务器不支持 Range 时，curl -C - 以 33 退出。关掉续传再下一次。
use_resume=1

download() {
    local status
    echo "Downloading $FILE_NAME to $DOWNLOAD_DIR..."
    if [ "$use_resume" -eq 1 ]; then
        curl -fL -C - -o "$FILE_PATH" "$DOWNLOAD_URL"
        status=$?
        if [ "$status" -eq 33 ]; then
            echo "Server does not support resume; downloading from the start."
            use_resume=0
            curl -fL -o "$FILE_PATH" "$DOWNLOAD_URL"
            return $?
        fi
        return "$status"
    fi
    curl -fL -o "$FILE_PATH" "$DOWNLOAD_URL"
}

attempts=0
while true; do
    if download; then
        echo "Download completed: $FILE_PATH"
        exit 0
    fi

    if [ "$MAX_RETRIES" -le 0 ]; then
        echo "Error: Download failed. No retry is configured."
        exit 1
    fi

    attempts=$((attempts + 1))
    if [ "$attempts" -ge "$MAX_RETRIES" ]; then
        echo "Error: Download failed after $MAX_RETRIES attempts."
        exit 1
    fi
    echo "Retrying... ($attempts/$MAX_RETRIES)"
    sleep 2
done
