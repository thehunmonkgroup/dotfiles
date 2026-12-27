if [ -d "${HOME}/Android/Sdk" ]; then
  export ANDROID_HOME="${HOME}/Android/Sdk"
  export SDK_BASE="${ANDROID_HOME}/cmdline-tools/latest"
  case ":${PATH}:" in
    ":${ANDROID_HOME}/platform-tools:${SDK_BASE}/bin:"*) ;;
    *) export PATH="${ANDROID_HOME}/platform-tools:${SDK_BASE}/bin:${PATH}" ;;
  esac
fi

if [ -x "${HOME}/snap/flutter/common/flutter/bin/flutter" ]; then
  case ":${PATH}:" in
    *":${HOME}/snap/flutter/common/flutter/bin:"*) ;;
    *) export PATH="${PATH}:${HOME}/snap/flutter/common/flutter/bin" ;;
  esac
fi
