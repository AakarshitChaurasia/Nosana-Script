#!/bin/bash
# =============================================
# Nosana GPU Host Setup for Hive OS
# =============================================

# ---- Update system and install dependencies ----
echo "Updating system and installing dependencies..."
sudo apt update -y
sudo apt install -y curl wget gnupg lsb-release apt-transport-https ca-certificates

# ---- Install Docker if not already installed ----
if ! command -v docker &> /dev/null; then
  echo "Installing Docker..."
  curl -fsSL https://get.docker.com -o get-docker.sh
  sh get-docker.sh
  sudo systemctl enable docker
  sudo systemctl start docker
fi

# ---- Install NVIDIA Container Toolkit ----
echo "Installing NVIDIA Container Toolkit..."
distribution=$(. /etc/os-release;echo $ID$VERSION_ID)
curl -s -L https://nvidia.github.io/libnvidia-container/gpgkey | sudo apt-key add -
curl -s -L https://nvidia.github.io/libnvidia-container/$distribution/libnvidia-container.list | sudo tee /etc/apt/sources.list.d/libnvidia-container.list
sudo apt update
sudo apt install -y nvidia-container-toolkit
sudo systemctl restart docker

# ---- Verify GPU support ----
echo "Checking GPU availability..."
nvidia-smi || { echo "❌ NVIDIA drivers not detected! Please install compatible drivers."; exit 1; }

# ---- Run Nosana setup ----
echo "Installing Nosana host node..."
bash <(wget -qO- https://nosana.com/start.sh)

echo "✅ Nosana host setup complete!"
echo "Use: 'docker ps' to verify container is running."
echo "Logs: 'docker logs -f <container_id>'"
