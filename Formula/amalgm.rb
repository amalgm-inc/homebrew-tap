class Amalgm < Formula
  include Language::Node::Shebang

  desc "Runtime that connects this computer to an Amalgm workspace"
  homepage "https://amalgm.ai"
  url "https://registry.npmjs.org/amalgm/-/amalgm-0.1.267-main.52283578882.tgz"
  version "0.1.267-main.52283578882"
  sha256 "66807246a0d2d22b112f1dd884d237a11461cdb211edd876e0837fca94c7bb3c"
  license :cannot_represent

  livecheck do
    url "https://registry.npmjs.org/amalgm/latest"
    regex(/"version"\s*:\s*"([^"]+)"/i)
  end

  depends_on "node@24"

  def install
    # Use node@24's own npm; Homebrew's npm helper otherwise looks for the unversioned node formula.
    ENV.prepend_path "PATH", formula_opt_bin("node@24")
    # better-sqlite3 and node-pty build their native modules in install scripts, so they must run.
    # Amalgm promotes builds within hours of publishing their @amalgm dependencies, so Homebrew's
    # one-day npm release cooldown would refuse them. npm-shrinkwrap.json already pins every
    # dependency to an exact version and sha512, and the tarball above is pinned by sha256.
    system "npm", "install", *std_npm_args(ignore_scripts: false).grep_v(/^--min-release-age/)
    bin.install_symlink libexec.glob("bin/*")
    rewrite_shebang detected_node_shebang, libexec/"lib/node_modules/amalgm/dist/main.js"
  end

  test do
    assert_equal version.to_s, shell_output("#{bin}/amalgm --version").strip
    assert_match "amalgm", shell_output("#{bin}/amalgm --help")
  end
end
