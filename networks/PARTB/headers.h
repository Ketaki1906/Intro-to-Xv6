#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <fcntl.h>
#include <unistd.h>
#include <sys/socket.h>
#include <sys/types.h>
#include <netinet/in.h>
#include <arpa/inet.h>
#include <pthread.h>
#include <sys/time.h>
#include <sys/select.h>
#include <sys/ioctl.h>
#include <time.h>


#define PORT_NUMBER 8080
#define MAX_LEN 1024
#define CHUNK_SIZE 5
#define TIMEOUT_VALUE 2
#define MIN_TIMEOUT 1
