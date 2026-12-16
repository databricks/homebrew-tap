class Genie < Formula
  desc "Coding agent specialized for data and AI work"
  homepage "https://github.com/databricks/genie-code-cli"

  version "0.6.0"

  download_prefix = "https://github.com/databricks/genie-code-cli/releases/download"
  arch_string = Hardware::CPU.intel? ? "x86_64" : "aarch64"
  darwin_url = "#{download_prefix}/v#{version}/genie-package-#{arch_string}-apple-darwin.tar.gz"
  linux_url = "#{download_prefix}/v#{version}/genie-package-#{arch_string}-unknown-linux-musl.tar.gz"

  darwin_x86_64_sha = "f917fc58f9a0fcefc3b08ce5f6f407a6448ab1bfc4ecd6e1c14e04b65388552d"
  darwin_aarch64_sha = "771ccdacb3028eb54c40556ccbfb25b32d65d698463e70e26eb1a9e419998ddb"
  linux_x86_64_sha = "500ed0657427335f286fdf03e608b3167fc65faaa61aed7b97aae5d5ae377d3d"
  linux_aarch64_sha = "4f484c94b15b48ec7c1788b643fd7a8d235d2d48b5b7c42ab55893a612fe5310"

  if OS.mac? && Hardware::CPU.intel?
    url darwin_url
    sha256 darwin_x86_64_sha
  end

  if OS.mac? && Hardware::CPU.arm?
    url darwin_url
    sha256 darwin_aarch64_sha
  end

  if OS.linux? && Hardware::CPU.intel?
    url linux_url
    sha256 linux_x86_64_sha
  end

  if OS.linux? && Hardware::CPU.arm? && Hardware::CPU.is_64_bit?
    url linux_url
    sha256 linux_aarch64_sha
  end

  def install
    # genie finds its bundled tools (rg, bwrap, the code-mode host) by walking up from its own
    # location to genie-package.json, so the package must stay intact. The release installer
    # (install.sh) does the same: it unpacks the whole package and symlinks bin/genie onto PATH.
    libexec.install Dir["*"]
    bin.install_symlink libexec/"bin/genie"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/genie --version")
  end
end
