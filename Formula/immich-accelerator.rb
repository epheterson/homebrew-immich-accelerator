class ImmichAccelerator < Formula
  desc "Run Immich compute natively on Apple Silicon"
  homepage "https://github.com/epheterson/immich-apple-silicon"
  url "https://github.com/epheterson/immich-apple-silicon/archive/refs/tags/v1.19.1.tar.gz"
  sha256 "1672bce136a800c406904e8554c0ff735aab8e232fcb0be1f39604c0a3e5fbf9"
  license "MIT"

  resource "ml" do
    url "https://github.com/epheterson/immich-ml-metal/archive/958a80e609b90bcd9003add75d38c8be7aa1afb9.tar.gz"
    sha256 "36e9ab22021f052b6710ed9c0c8c0e2e318c4f78df8388ad23cfb63b5ec0d705"
  end

  resource "native_ml" do
    url "https://github.com/epheterson/immich-apple-silicon/releases/download/v1.19.1/immich-ml-native-1.19.1-macos-arm64.tar.gz"
    sha256 "b622b8339082c7508ce826f20189b9f4871a80d06a9c1f44027c921eda50cfa0"
  end

  resource "service_launcher" do
    url "https://github.com/epheterson/immich-apple-silicon/releases/download/v1.19.1/immich-accelerator-service-1.19.1.tar.gz"
    sha256 "744bd1a66db8f28b14078b426a3fce068502d8533d7c2b738e86efaa20a6c37f"
  end

  depends_on :macos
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
