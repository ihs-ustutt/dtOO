ARG CONTAINER=atismer/dtoo-base-opensuse
ARG TAG=latest

FROM alpine/git AS repo
ARG GIT_REV=main
WORKDIR /
RUN echo "GIT_REV=$GIT_REV" && git clone https://github.com/ihs-ustutt/dtOO.git
WORKDIR /dtOO
ARG PR_NO=
RUN if [ ! -z "$PR_NO" ]; then git fetch origin pull/${PR_NO}/head:pr${PR_NO} ; fi
RUN git checkout ${GIT_REV}
RUN git submodule init
RUN git submodule update
COPY . /dtOO.local

FROM ${CONTAINER}:${TAG} AS base
ARG CBASE=
COPY --from=repo /dtOO${CBASE} /dtOO
SHELL ["/bin/bash", "-c", "-l" ]

ARG NCPU=4

WORKDIR /dtOO
RUN mkdir build

WORKDIR /dtOO/build
RUN cmake \
  -DCMAKE_INSTALL_PREFIX=${DTOO_EXTERNLIBS} \
  -DCMAKE_BUILD_TYPE=RelWithDebInfo \
  -DPython3_EXECUTABLE=$(which python3) \
  ..
RUN make -j ${NCPU} install

ENV PYTHONPATH=/dtOO-install/tools:/dtOO-install/scripts/python
WORKDIR /dtOO/demo/
