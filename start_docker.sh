docker run -d -v ~/legacy/data:/var/lib/legacy -v ~/legacy/log:/var/log/legacy -p 6030:6030 -p 6041:6041 -p 6043-6060:6043-6060 -p 6043-6060:6043-6060/udp legacy/legacy
