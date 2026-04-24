FROM ubuntu:resolute

WORKDIR /

# install basics
RUN apt-get update && apt-get install -y --no-install-recommends \
        apt-utils\
        wget &&\
        apt-get clean && \
        rm -rf /var/lib/apt/lists/*

#install java 17
RUN apt-get update -y && apt-get install default-jre -y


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
VOLUME [ "/mc-server/*" ]
#start server
CMD ["java", "-Xmx4G", "-Xms4G", "-jar", "/mc-server/server.jar", "nogui"]
