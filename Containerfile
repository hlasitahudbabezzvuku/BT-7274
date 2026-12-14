ARG BASE_IMAGE=quay.io/fedora/fedora-bootc:rawhide
ARG VARIANT

FROM ${BASE_IMAGE}
ARG VARIANT

COPY files/ /tmp/build/files/
COPY main.sh /tmp/build/main.sh
COPY scripts/ /tmp/build/scripts/
COPY variants/ /tmp/build/variants/

RUN /tmp/build/main.sh ${VARIANT}
