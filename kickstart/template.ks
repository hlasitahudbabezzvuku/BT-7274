# Run the terminal (TUI) installer instead of the GTK3 one
text

# Activate networking so Anaconda can fetch the container image
network --bootproto=dhcp --activate

# Deploy the selected BT-7274 bootc image
ostreecontainer --url=__IMAGE_NAMESPACE__/__VARIANT__:latest --no-signature-verification
