# Activate networking so Anaconda can fetch the container image
network --bootproto=dhcp --activate

# Deploy the selected BT-7274 bootc image
ostreecontainer --url=__IMAGE_NAMESPACE__/__VARIANT__:__FEDORA_VERSION__ --no-signature-verification
