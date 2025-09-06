#include "user.h"

int main(int argc, char *argv[])
{
    if (argc < 2)
    {
        printf("Error in command: Usage is getsyscount <mask> <command> [args]\n");
        exit(0);
    }

    int mask = atoi(argv[1]);

    int pid = fork();
    if (pid == 0)
    {
        exec(argv[2], &argv[2]);
        printf("exec %s failed\n", argv[2]);
        exit(1);
    }
    else if (pid > 0)
    {
        int status;
        wait(&status);
        getsyscount(mask);
    }
    else
    {
        printf("Fork failed");
    }
    exit(0);
}