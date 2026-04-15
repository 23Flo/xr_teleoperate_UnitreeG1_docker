#Besaimage, xr_teleoperate is tested on 20.04 and 22.04
FROM ubuntu:22.04

ENV DEBIAN_FRONTEND=noninteractive
ENV LANG=C.UTF-8
ENV tv=/opt/venv
ENV PATH="${tv}/bin:$PATH"

RUN apt-get update && apt-get install -y \
    git \
    curl \
    wget \
    ca-certificates \
    openssl \
    python3.10 \
    python3.10-venv \
    python3.10-dev \
    python3-pip \
    libgl1 \
    libgl1-mesa-dri \
    libglib2.0-0 \
    libsm6 \
    libxext6 \
    libxrender-dev \
    libeigen3-dev \
    libboost-all-dev 
    #&& rm -rf /var/lib/apt/lists/*

RUN python3.10 -m venv $tv

RUN pip install --upgrade pip \
    && pip install \
        numpy==1.26.4 \
        pin 
        

#xr_teleoperation
WORKDIR /workspace

RUN git clone --recurse-submodules --depth 1 \
    https://github.com/unitreerobotics/xr_teleoperate.git

WORKDIR /workspace/xr_teleoperate

#robotpkg for pinocchio
#RUN apt install -qqy lsb-release curl
#RUN mkdir -p /etc/apt/keyrings
#RUN curl http://robotpkg.openrobots.org/packages/debian/robotpkg.asc | tee /etc/apt/keyrings/robotpkg.asc
#RUN echo "deb [arch=amd64 signed-by=/etc/apt/keyrings/robotpkg.asc] http://robotpkg.openrobots.org/packages/debian/pub $(lsb_release -cs) robotpkg" \ 
#| tee /etc/apt/sources.list.d/robotpkg.list
#RUN apt install -qqy robotpkg-py3*-pinocchio

RUN pip install -e teleop/teleimager --no-deps
RUN pip install casadi
RUN pip install -e teleop/televuer
RUN pip install params_proto==2.13.2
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
ENTRYPOINT [ "python3", "teleop_hand_and_arm.py" ]
CMD [ "--sim", "--headless" ]