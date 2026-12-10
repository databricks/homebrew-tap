class Genie < Formula
  desc "Coding agent specialized for data and AI work"
  homepage "https://github.com/databricks/genie-code-cli"

  version "0.5.1"

  download_prefix = "https://github.com/databricks/genie-code-cli/releases/download"
  arch_string = Hardware::CPU.intel? ? "x86_64" : "aarch64"
  darwin_url = "#{download_prefix}/v#{version}/genie-package-#{arch_string}-apple-darwin.tar.gz"
  linux_url = "#{download_prefix}/v#{version}/genie-package-#{arch_string}-unknown-linux-musl.tar.gz"

  darwin_x86_64_sha = "80d25ca0efb4259cc130e0127d7f4eca86a5a386aa67f6ba8f42e71b36c4cb66"
  darwin_aarch64_sha = "25aec6cd467ebd72bb1107914fa0a22dbc0cef4b899519094d904fbccdc1e862"
  linux_x86_64_sha = "8159da5c919a1d6018466c10e83cf4bbe767bcc947a7963928600585b267ad9a"
  linux_aarch64_sha = "839a594070220e51d2f2412fb5ce1f9a3ed0dd995c2ccff889816cacccf1246d"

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
