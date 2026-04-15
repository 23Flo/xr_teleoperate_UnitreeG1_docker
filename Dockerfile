#Besaimage, xr_teleoperate is tested on 20.04 and 22.04
FROM ubuntu:22.04

ENV DEBIAN_FRONTEND=noninteractive
ENV LANG=C.UTF-8

RUN apt-get update && apt-get install -y \
    git \
    curl \
    wget \
    ca-certificates \
    openssl \
    ufw \
    libgl1 \
    libgl1-mesa-dri \
    libglib2.0-0 \
    libsm6 \
    libxext6 \
    libxrender-dev \
    libeigen3-dev \
    libboost-all-dev 
    #&& rm -rf /var/lib/apt/lists/*

RUN wget -q https://repo.anaconda.com/miniconda/Miniconda3-latest-Linux-x86_64.sh -O /tmp/miniconda.sh \
    && bash /tmp/miniconda.sh -b -p /opt/conda \
    && rm /tmp/miniconda.sh

ENV PATH="/opt/conda/envs/tv/bin:/opt/conda/bin:$PATH"

RUN conda tos accept --override-channels --channel https://repo.anaconda.com/pkgs/main \
&& conda tos accept --override-channels --channel https://repo.anaconda.com/pkgs/r

RUN conda create -n tv python=3.10 pinocchio=3.1.0 numpy=1.26.4 -c conda-forge -y

SHELL ["conda", "run", "-n", "tv", "/bin/bash", "-c"]

#xr_teleoperation
WORKDIR /workspace

RUN git clone --recurse-submodules --depth 1 \
    https://github.com/unitreerobotics/xr_teleoperate.git

WORKDIR /workspace/xr_teleoperate

RUN pip install logging-mp
RUN pip install -e teleop/teleimager --no-deps
#RUN pip install casadi
RUN pip install -e teleop/televuer
#RUN pip install params_proto==2.13.2
RUN pip install -U 'vuer[all]'
RUN pip install -r requirements.txt


WORKDIR /workspace/xr_teleoperate/teleop/televuer

RUN openssl req -x509 -nodes -days 365 -newkey rsa:2048 -keyout key.pem -out cert.pem -subj "/C=US/ST=STATE/O=ORGCN=xr-teleoperate" 
RUN mkdir -p /root/.config/xr_teleoperate/
RUN cp cert.pem key.pem /root/.config/xr_teleoperate/

#unitree_sdk2_python
WORKDIR /workspace
RUN git clone https://github.com/unitreerobotics/unitree_sdk2_python.git
RUN pip install -e /workspace/unitree_sdk2_python
#RUN pip install -r requirements.txt

EXPOSE 8012
EXPOSE 60001

WORKDIR /workspace/xr_teleoperate/teleop
ENTRYPOINT ["/opt/conda/envs/tv/bin/python", "teleop_hand_and_arm.py"]
CMD [ "--sim", "--headless" ]