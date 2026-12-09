FROM ubuntu:22.04 AS build
ENV DEBIAN_FRONTEND=noninteractive
RUN apt-get update && apt-get install -y --no-install-recommends git ca-certificates build-essential cmake libgl1-mesa-dev libsdl2-dev libsdl2-image-dev libsdl2-ttf-dev libsdl2-gfx-dev libopenal-dev libboost-all-dev libdirectfb-dev libst-dev libsqlite3-dev && rm -rf /var/lib/apt/lists/*
RUN git init /src && git -C /src remote add origin https://github.com/vi3itor/GameplayFootball.git && git -C /src fetch --depth 1 origin 68159a2f0f96eec8ebba26ab7820130f36b922a7 && git -C /src checkout --detach FETCH_HEAD && test "$(git -C /src rev-parse HEAD)" = 68159a2f0f96eec8ebba26ab7820130f36b922a7
WORKDIR /src
RUN cmake -S . -B /tmp/gf-build -DCMAKE_BUILD_TYPE=Release && cmake --build /tmp/gf-build -j2
FROM ubuntu:22.04
ENV DEBIAN_FRONTEND=noninteractive DISPLAY=:99 LIBGL_ALWAYS_SOFTWARE=1 ALSOFT_DRIVERS=null
RUN apt-get update && apt-get install -y --no-install-recommends libgl1-mesa-dri libgl1 libglx-mesa0 libsdl2-2.0-0 libsdl2-image-2.0-0 libsdl2-ttf-2.0-0 libsdl2-gfx-1.0-0 libopenal1 libboost-system1.74.0 libboost-thread1.74.0 libboost-filesystem1.74.0 libsqlite3-0 xvfb xauth x11vnc x11-utils websockify openbox tini ca-certificates git && rm -rf /var/lib/apt/lists/* && useradd --create-home game
WORKDIR /game
COPY --from=build /tmp/gf-build/gameplayfootball /game/gameplayfootball
COPY --from=build /src/data/ /game/
COPY --from=build /src/LICENSE /game/LICENSE
COPY index.html /web/index.html
COPY assets /web/assets
COPY css /web/css
COPY js /web/js
COPY partido /web/partido
RUN git clone --depth 1 --branch v1.5.0 https://github.com/novnc/noVNC.git /tmp/novnc && cp -R /tmp/novnc/core /tmp/novnc/vendor /web/partido/ && cp /tmp/novnc/LICENSE.txt /web/partido/noVNC-LICENSE.txt && rm -rf /tmp/novnc && chown -R game:game /game /web && chmod +x /web/partido/start.sh
USER game
EXPOSE 6080
ENTRYPOINT ["/usr/bin/tini","--","/web/partido/start.sh"]
