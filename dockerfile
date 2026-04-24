FROM ubuntu:resolute

WORKDIR /

# install Python basics
RUN apt-get update && apt-get install -y --no-install-recommends \
        apt-utils\
        python3-dev\
        python3-pip\
        python3-wheel\
        iputils-ping \
        wget\
        less\
        screen\
        j2cli &&\
        apt-get clean && \
        rm -rf /var/lib/apt/lists/*

#install java 17
RUN apt-get update -y && apt-get install default-jre -y

#install dependencies for mincraft
COPY requirements.txt ./
RUN pip3 install --no-cache-dir --break-system-packages --root-user-action=ignore requests -r requirements.txt

#make and install minecraft directory 
RUN mkdir mc-server
RUN wget -P /mc-server "https://piston-data.mojang.com/v1/objects/84194a2f286ef7c14ed7ce0090dba59902951553/server.jar"

WORKDIR /mc-server

#run server and edit eula
RUN java -Xmx4G -Xms4G -jar server.jar nogui
RUN rm -rf /mc-server/eula.txt
COPY eula.txt /mc-server/

# copy minecraft configs 
COPY /configs/server.properties /mc-server/
COPY /configs/whitelist.json /mc-server/
COPY /configs/banned-ips.json /mc-server/
COPY /configs/banned-players.json /mc-server/

#expose minecraft port
EXPOSE 25565

#start server
CMD ["java", "-Xmx4G", "-Xms4G", "-jar", "/mc-server/server.jar", "nogui"]
