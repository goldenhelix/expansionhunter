FROM ubuntu:20.04 AS expansionhunterbuilder


# Install gcc, g++, cmake, and required dependencies
RUN apt-get update && \
    DEBIAN_FRONTEND=noninteractive apt-get install -y  --no-install-recommends \
    build-essential cmake git libbz2-dev libcurl4-openssl-dev liblzma-dev libssl-dev zlib1g-dev \
    ca-certificates \
    && rm -rf /var/lib/apt/lists/* \
    && update-ca-certificates

# Build ExpansionHunter
WORKDIR /app
RUN mkdir /app/ExpansionHunter
RUN git clone https://github.com/goldenhelix/expansionhunter.git ExpansionHunter

WORKDIR /app/ExpansionHunter
RUN mkdir build && \
    cd build && \
    cmake -DCMAKE_FIND_PACKAGE_PREFER_CONFIG=ON .. && \
    make -j10

# Final Stage - would prefer debian:bookworm-20241202-slim
FROM ubuntu:20.04
# Install runtime dependencies for the binary (libraries linked against)
# Debian bookworm is compatible with the libraries used on Ubuntu 20.04 for this purpose.
RUN apt-get update && \
    DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
    libbz2-1.0 libcurl4 openssl liblzma5 zlib1g curl ca-certificates \
    && rm -rf /var/lib/apt/lists/* \
    && update-ca-certificates

# Copy the binary from the builder stage into the final image
# The binary is located at /app/ExpansionHunter/bin/ExpansionHunter in the builder stage.
COPY --from=expansionhunterbuilder /app/ExpansionHunter/build/install/bin/* /usr/local/bin/

RUN curl -L https://github.com/indygreg/python-build-standalone/releases/download/20241016/cpython-3.10.15+20241016-x86_64_v2-unknown-linux-gnu-install_only.tar.gz -o /opt/python-3.10.tar.gz \
   && tar -xvf /opt/python-3.10.tar.gz -C /opt/ \
   && rm /opt/python-3.10.tar.gz 

ENV PATH="/opt/python/bin:$PATH"

# Set the default command when the container starts
CMD ["ExpansionHunter"]