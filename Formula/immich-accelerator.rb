class ImmichAccelerator < Formula
  desc "Run Immich compute natively on Apple Silicon"
  homepage "https://github.com/epheterson/immich-apple-silicon"
  url "https://github.com/epheterson/immich-apple-silicon/archive/refs/tags/v1.21.2.tar.gz"
  sha256 "9b8e573f61efc8c8f5bd0b3fde0c19719d4b0b73618d79bf814c534047115b1d"
  license "MIT"

  resource "ml" do
    url "https://github.com/epheterson/immich-ml-metal/archive/f3a24be4da10df81da64391689ba0288f05c8bf3.tar.gz"
    sha256 "d55338a0c445f8663feaea3cfd9e160597e705ab429408bf11c77fd24296e5be"
  end

  resource "native_ml" do
    url "https://github.com/epheterson/immich-apple-silicon/releases/download/v1.21.2/immich-ml-native-1.21.2-macos-arm64.tar.gz"
    sha256 "cc34b4e2e6334a9fedddd3e7739961ec2fa0d302d9532efb99f43fb34940019a"
  end

  resource "native_core" do
    url "https://github.com/epheterson/immich-apple-silicon/releases/download/v1.21.2/immich-native-core-1.21.2-macos-arm64.tar.gz"
    sha256 "8b084bd7693f6e275ee660cf1cafd072cb1ce3a73c263e63b6ef5bc0a8b61faa"
  end

  resource "service_launcher" do
    url "https://github.com/epheterson/immich-apple-silicon/releases/download/v1.21.2/immich-accelerator-service-1.21.2.tar.gz"
    sha256 "d3b7d8859599c513c7218e683f52ee1fffa6665666c069f2363d87a93e3467f6"
  end

  depends_on macos: :sequoia
  depends_on arch: :arm64
  # node@24 is the keg-only LTS that satisfies Immich's
  # engines.node pin. The default node formula tracks
  # mainline, which is past what Immich supports.
  depends_on "node@24"
  depends_on "vips"
  depends_on "libpq"
  depends_on "python@3.13"
  # GNU gzip for gzip --rsyncable. Apple's BSD gzip does
  # not support that flag, and Immich's database-backup
  # service pipes pg_dump stdout through it.
  depends_on "gzip"

  def install
    libexec.install Dir["*"]
    resource("ml").stage do
      (libexec/"ml").install Dir["*"]
    end
    resource("native_ml").stage do
      (libexec/"native-ml").install Dir["*"]
    end
    resource("native_core").stage do
      (libexec/"native-core").install Dir["*"]
    end
    resource("service_launcher").stage do
      libexec.install Dir["*"]
    end
    # Wrapper uses the ML venv Python so the CLI inherits its
    # third-party deps (fastapi, uvicorn - required by the
    # dashboard and already pinned in ml/requirements.txt).
    # Prevents ModuleNotFoundError on fresh installs where
    # Homebrew's python3.13 has no extra packages. (Issue #17.)
    (bin/"immich-accelerator").write <<~SH
      #!/bin/bash
      VENV_PY="#{libexec}/ml/venv/bin/python3"
      if [ ! -x "\$VENV_PY" ]; then
        echo "immich-accelerator: ML venv missing or broken (expected: \$VENV_PY)." >&2
        echo "This usually means the post-install step failed during brew install/upgrade." >&2
        echo "Fix with: brew reinstall immich-accelerator" >&2
        exit 1
      fi
      # Don't write .pyc into the Cellar. Python would otherwise
      # create __pycache__ next to the installed modules; if the CLI
      # is ever run as root (sudo, or a root service) those files are
      # root-owned and break "brew cleanup". (Issue #86.)
      export PYTHONDONTWRITEBYTECODE=1
      export PYTHONPATH="#{libexec}:\$PYTHONPATH"
      cd "#{libexec}"
      exec "\$VENV_PY" -m immich_accelerator "\$@"
    SH
  end

  # The ML venv is built after install by scripts/build-ml-venv.sh, which
  # also fails the install loudly if the venv is missing anything (#17,
  # #105). Homebrew 7 deprecated post_install for post_install_steps; a
  # Homebrew old enough not to have it still gets post_install.
  if respond_to?(:post_install_steps)
    post_install_steps do
      run "/bin/bash",
          args:           ["{{libexec}}/scripts/build-ml-venv.sh",
                           "{{HOMEBREW_PREFIX}}/opt/python@3.13/bin/python3.13", "{{libexec}}"],
          print_stdout:   true,
          network_access: true,
          writable_paths: ["{{libexec}}/ml"]
    end
  else
    def post_install
      system "/bin/bash", libexec/"scripts/build-ml-venv.sh",
             Formula["python@3.13"].opt_bin/"python3.13", libexec
    end
  end

  def caveats
    <<~EOS
      To get started:
        immich-accelerator setup

      Homebrew 5.1.15+ silently skips untrusted taps during upgrades.
      So future releases reach you, run once:
        brew trust epheterson/immich-accelerator
    EOS
  end

  service do
    run opt_libexec/"Immich Accelerator Service.app/Contents/MacOS/immich-accelerator-service"
    keep_alive true
    log_path var/"log/immich-accelerator.log"
    error_log_path var/"log/immich-accelerator-error.log"
  end

  test do
    # --version exits before lazy third-party imports load, so
    # it's not enough on its own. Force-load the dashboard app
    # so we catch ModuleNotFoundError on fastapi/uvicorn at
    # brew audit / brew test time instead of in the wild.
    assert_match "immich-accelerator", shell_output("#{bin}/immich-accelerator --version")
    system "/bin/bash", libexec/"scripts/build-ml-venv.sh", "--verify",
           Formula["python@3.13"].opt_bin/"python3.13", libexec
  end
end
