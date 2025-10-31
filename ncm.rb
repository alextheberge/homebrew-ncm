# NCM (Network Connectivity Monitor) Homebrew Formula
# This formula allows installing NCM via Homebrew on macOS and Linux

class Ncm < Formula
  desc "Network Connectivity Monitor - Adaptive network health monitoring with SLA tracking"
  homepage "https://github.com/alextheberge/NetTime"
  url "https://github.com/alextheberge/NetTime/archive/refs/tags/v1.8.0.tar.gz"
  sha256 "0019dfc4b32d63c1392aa264aed2253c1e0c2fb09216f8e2cc269bbfb8bb49b5"
  license "Apache-2.0"
  head "https://github.com/alextheberge/NetTime.git", branch: "main"

  # Minimum Go version required
  depends_on "go" => :build

  def install
    # Build the binary
    system "go", "build", *std_go_args(ldflags: "-s -w"), "-o", bin/"ncm", "."

    # Install shell completions (if supported)
    # generate_completions_from_executable(bin/"ncm", "completion")

    # Create default config directory
    (etc/"ncm").mkpath

    # Install example configuration
    if File.exist?("config.sample.yaml")
      (etc/"ncm").install "config.sample.yaml" => "config.yaml.example"
    end

    # Install documentation
    doc.install "README.md" if File.exist?("README.md")
    doc.install Dir["docs/*"] if Dir.exist?("docs")

    # Install LICENSE
    prefix.install "LICENSE" if File.exist?("LICENSE")
  end

  def post_install
    # Create user data directory
    (var/"ncm").mkpath
    (var/"log/ncm").mkpath

    # Set permissions
    chmod 0755, var/"ncm"
    chmod 0755, var/"log/ncm"
  end

  def caveats
    <<~EOS
      NCM has been installed!

      Configuration:
        Default config location: #{etc}/ncm/config.yaml
        Example config: #{etc}/ncm/config.yaml.example
        Data directory: #{var}/ncm
        Log directory: #{var}/log/ncm

      Quick Start:
        1. Create your config:
           cp #{etc}/ncm/config.yaml.example #{etc}/ncm/config.yaml
           # Edit the config file with your targets

        2. Run the interactive wizard:
           ncm wizard

        3. Start monitoring:
           ncm monitor

        4. Or use daemon mode:
           ncm daemon start

      For more information:
        ncm --help
        https://github.com/alextheberge/NetTime

      Note: Some features (ICMP ping, traceroute) may require elevated privileges.
            Run with sudo if needed: sudo ncm monitor
    EOS
  end

  service do
    run [opt_bin/"ncm", "monitor", "--config", etc/"ncm/config.yaml"]
    keep_alive true
    log_path var/"log/ncm/ncm.log"
    error_log_path var/"log/ncm/ncm.error.log"
    environment_variables NCM_OUTPUT_FILE: var/"ncm/events.jsonl"
  end

  test do
    # Test that the binary works
    assert_match "ncm version #{version}", shell_output("#{bin}/ncm --version")

    # Test config validation
    system bin/"ncm", "config", "validate"

    # Test that help works
    system bin/"ncm", "--help"
    system bin/"ncm", "monitor", "--help"
    system bin/"ncm", "daemon", "--help"
  end
end
