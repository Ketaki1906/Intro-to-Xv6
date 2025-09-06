#include "headers.h"

char board[9];
pthread_mutex_t lock = PTHREAD_MUTEX_INITIALIZER;
int result_status = 0;

// Player 1 : 0 (player starts the game and plays 'X')
// Player 2 : 1 (plays 'O'))

int player1_socket_fd;
int player1_index = 0;
int player1_winner_status = -1;
int player2_socket_fd;
int player2_index = 1;
int player2_winner_status = -1;

void initialise_board()
{
    for (int i = 0; i < 9; i++)
    {

        board[i] = '~';
    }
}

void print_board(char *buffer)
{
    sprintf(buffer, "\n %c | %c | %c \n---|---|---\n %c | %c | %c \n---|---|---\n %c | %c | %c \n",
            board[0], board[1], board[2],
            board[3], board[4], board[5],
            board[6], board[7], board[8]);
}

void get_local_ip()
{
    struct ifaddrs *ifaddr, *ifa;
    char host[NI_MAXHOST];

    if (getifaddrs(&ifaddr) == -1)
    {
        perror("getifaddrs");
        exit(EXIT_FAILURE);
    }

    for (ifa = ifaddr; ifa != NULL; ifa = ifa->ifa_next)
    {
        if (ifa->ifa_addr == NULL)
            continue;

        if (ifa->ifa_addr->sa_family == AF_INET)
        {
            int s = getnameinfo(ifa->ifa_addr, sizeof(struct sockaddr_in), host, NI_MAXHOST, NULL, 0, NI_NUMERICHOST);
            if (s != 0)
            {
                printf("getnameinfo() failed: %s\n", gai_strerror(s));
                exit(EXIT_FAILURE);
            }
            // printf("Interface: %s\tAddress: %s\n", ifa->ifa_name, host);
        }
    }
    freeifaddrs(ifaddr);
}

void *send_request_for_move1(void *arg)
{

    char buffer[MAX_LEN];
    memset(buffer, 0, MAX_LEN);

    // Sending the board to player
    print_board(buffer);
    send(player1_socket_fd, buffer, sizeof(buffer), 0);

    // Sending prompt for the player's move
    memset(buffer, 0, MAX_LEN);
    sprintf(buffer, "Your turn (Player %d). Enter move (1-9): ", player1_index + 1);
    send(player1_socket_fd, buffer, sizeof(buffer), 0);
    return NULL;
}

void *send_request_for_move2(void *arg)
{

    char buffer[MAX_LEN];
    memset(buffer, 0, MAX_LEN);

    // Sending the board to player
    print_board(buffer);
    send(player2_socket_fd, buffer, sizeof(buffer), 0);

    // Sending prompt for the player's move
    memset(buffer, 0, MAX_LEN);
    sprintf(buffer, "Your turn (Player %d). Enter move (1-9): ", player2_index + 1);
    send(player2_socket_fd, buffer, sizeof(buffer), 0);
    return NULL;
}

void send_request_for_move_again1(void *arg)
{

    char buffer[MAX_LEN];
    memset(buffer, 0, MAX_LEN);

    // Sending the board to player
    print_board(buffer);
    send(player1_socket_fd, buffer, sizeof(buffer), 0);

    // Sending prompt for the player's move
    memset(buffer, 0, MAX_LEN);
    sprintf(buffer, "Invalid move (Player %d). Enter move again from (1-9): ", player1_index + 1);
    send(player1_socket_fd, buffer, sizeof(buffer), 0);
}

void send_request_for_move_again2(void *arg)
{

    char buffer[MAX_LEN];
    memset(buffer, 0, MAX_LEN);

    // Sending the board to player
    print_board(buffer);
    send(player2_socket_fd, buffer, sizeof(buffer), 0);

    // Sending prompt for the player's move
    memset(buffer, 0, MAX_LEN);
    sprintf(buffer, "Invalid move (Player %d). Enter move again from (1-9): ", player2_index + 1);
    send(player2_socket_fd, buffer, sizeof(buffer), 0);
}

int check_draw()
{
    int check_flag = 0;
    for (int i = 0; i < 9; i++)
    {
        if (board[i] == '~')
        {
            return check_flag;
        }
    }
    check_flag = 1;
    return check_flag;
}

void *receive_move1(void *arg)
{
    char buffer[MAX_LEN];
    memset(buffer, 0, MAX_LEN);
    recv(player1_socket_fd, buffer, sizeof(buffer), 0);

    int move;
    move = atoi(buffer) - 1;

    if (move >= 0 && move < 9 && board[move] == '~')
    {
        board[move] = 'X';
        int win_combinations[8][3] = {{0, 1, 2}, {3, 4, 5}, {6, 7, 8}, {0, 3, 6}, {1, 4, 7}, {2, 5, 8}, {0, 4, 8}, {2, 4, 6}};

        for (int i = 0; i < 8; i++)
        {
            if (board[win_combinations[i][0]] == board[win_combinations[i][1]] && board[win_combinations[i][1]] == board[win_combinations[i][2]] && board[win_combinations[i][0]] != '~')
            {
                player1_winner_status = 1;
            }
            else if (check_draw() == 1)
            {
                player1_winner_status = 0;
            }
        }
    }

    return NULL;
}

void *receive_move2(void *arg)
{
    char buffer[MAX_LEN];
    memset(buffer, 0, MAX_LEN);
    recv(player2_socket_fd, buffer, sizeof(buffer), 0);

    int move;
    move = atoi(buffer) - 1;

    if (move >= 0 && move < 9 && board[move] == '~')
    {
        board[move] = 'O';
        int win_combinations[8][3] = {{0, 1, 2}, {3, 4, 5}, {6, 7, 8}, {0, 3, 6}, {1, 4, 7}, {2, 5, 8}, {0, 4, 8}, {2, 4, 6}};

        for (int i = 0; i < 8; i++)
        {
            if (board[win_combinations[i][0]] == board[win_combinations[i][1]] && board[win_combinations[i][1]] == board[win_combinations[i][2]] && board[win_combinations[i][0]] != '~')
            {
                player2_winner_status = 1;
            }
            else if (check_draw() == 1)
            {
                player2_winner_status = 0;
            }
        }
    }

    return NULL;
}

void send_result(int client_socket_fd, int winning_player_index, int draw_status)
{
    char buffer[MAX_LEN];
    // Sending result message
    if (draw_status == 1)
    {
        memset(buffer, 0, MAX_LEN);
        sprintf(buffer, "It is a draw");
        send(client_socket_fd, buffer, sizeof(buffer), 0);
    }
    else
    {
        memset(buffer, 0, MAX_LEN);
        sprintf(buffer, "Player %d wins", winning_player_index);
        send(client_socket_fd, buffer, sizeof(buffer), 0);
    }
    memset(buffer, 0, MAX_LEN);
    // Sending the board to player
    print_board(buffer);
    send(client_socket_fd, buffer, sizeof(buffer), 0);
}

void send_updated_board(int client_socket_fd)
{
    char buffer[MAX_LEN];
    memset(buffer, 0, MAX_LEN);

    // Sending the updated board to player
    print_board(buffer);
    send(client_socket_fd, buffer, sizeof(buffer), 0);
}

int check_client_willing_to_play(int client_socket_fd)
{
    char buffer[MAX_LEN];
    memset(buffer, 0, MAX_LEN);
    sprintf(buffer, "Are you willing to play the game?");
    send(client_socket_fd, buffer, sizeof(buffer), 0);
    memset(buffer, 0, MAX_LEN);
    recv(client_socket_fd, buffer, sizeof(buffer), 0);
    if (buffer[0] == 'Y')
    {
        return 1;
    }
    else if (buffer[0] == 'N')
    {
        return 0;
    }
}
int main()
{
    get_local_ip();

    int server_socket_fd, client1_socket_fd, client2_socket_fd, len;
    struct sockaddr_in server_address, client_address;

    server_socket_fd = socket(AF_INET, SOCK_STREAM, 0); // SOCK_STREAM implies scoket will be used for TCP
    if (server_socket_fd == -1)
    {
        printf("Server socket creation failed\n");
        exit(0);
    }

    bzero(&server_address, sizeof(server_address)); // initialises server addr to 0
    server_address.sin_family = AF_INET;            // specifies addr family of server is IPv4
    server_address.sin_addr.s_addr = INADDR_ANY;    // accept any connections in the network interface available on host
    server_address.sin_port = htons(PORT_NUMBER);   // sets port number for server

    int value1 = bind(server_socket_fd, (struct sockaddr *)&server_address, sizeof(server_address));
    if (value1 != 0)
    {
        printf("Socket binding failed\n");
        exit(0);
    }

    if ((listen(server_socket_fd, 1)) != 0)
    {
        printf("Listen failed...\n");
        exit(0);
    }

    len = sizeof(client_address);
    printf("Server started. Waiting for other players....\n");

    client1_socket_fd = accept(server_socket_fd, (struct sockaddr *)&client_address, &len);
    if (client1_socket_fd < 0)
    {
        printf("Server accept failed\n");
        exit(0);
    }

    printf("Player 1 connected\n");

    client2_socket_fd = accept(server_socket_fd, (struct sockaddr *)&client_address, &len);
    if (client2_socket_fd < 0)
    {
        printf("Server accept failed\n");
        exit(0);
    }

    printf("Player 2 connected\n");

    player1_socket_fd = client1_socket_fd;
    player2_socket_fd = client2_socket_fd;

    int game_continue1=1;
    int game_continue2=1;

    // int game_continue1 = check_client_willing_to_play(player1_socket_fd);
    // int game_continue2 = check_client_willing_to_play(player2_socket_fd);

    // if (game_continue1 == 0 && game_continue2 == 0)
    // {
    //     printf("Game ends");
    //     exit(0);
    // }
    // else if (game_continue1 == 1 && game_continue2 == 0)
    // {
    //     char buffer[MAX_LEN];
    //     memset(buffer, 0, MAX_LEN);
    //     sprintf(buffer, "Player 2 is not willing to continue");
    //     send(player1_socket_fd, buffer, sizeof(buffer), 0);
    //     printf("Game ends");
    //     exit(0);
    // }
    // else if (game_continue1 == 0 && game_continue2 == 1)
    // {
    //     char buffer[MAX_LEN];
    //     memset(buffer, 0, MAX_LEN);
    //     sprintf(buffer, "Player 1 is not willing to continue");
    //     send(player2_socket_fd, buffer, sizeof(buffer), 0);
    //     printf("Game ends");
    //     exit(0);
    // }
    // else
    // {
    //     char buffer[MAX_LEN];
    //     memset(buffer, 0, MAX_LEN);
    //     sprintf(buffer, "Both players are willing to continue");
    //     send(player1_socket_fd, buffer, sizeof(buffer), 0);
    //     send(player2_socket_fd, buffer, sizeof(buffer), 0);
    //     printf("Game starts");
    // }

    while (game_continue1 == 1 && game_continue2 == 1)
    {
        initialise_board();
        printf("Player 1 to use 'X' and Player 2 to use 'O'.\n");

        while (1)
        {
            printf("hello\n");
            pthread_t send_thread1, send_thread2;
            pthread_t receive_thread1, receive_thread2;
            // pthread_t send_thread3, send_thread4;

            // PLAYER 1 MOVE
            pthread_create(&send_thread1, NULL, send_request_for_move1, NULL); // Sending the prompt for the move to player 1
            pthread_create(&receive_thread1, NULL, receive_move1, NULL);       // Receiving move from the player

            pthread_join(send_thread1, NULL); // Waiting for the threads to finish (if needed)
            pthread_join(receive_thread1, NULL);

            if (player1_winner_status == 1)
            {
                send_result(player1_socket_fd, player1_index + 1, 0);
                send_result(player2_socket_fd, player1_index + 1, 0);
                player1_winner_status=-1;
                player2_winner_status=-1;
                break;
            }
            else if (player1_winner_status == 0)
            {
                send_result(player1_socket_fd, -1, 1);
                send_result(player2_socket_fd, -1, 1);
                player1_winner_status=-1;
                player2_winner_status=-1;
                break;
            }
            else
            {
                send_updated_board(player1_socket_fd);
            }

            // PLAYER 2 MOVE
            // Sending the prompt for the move to player 2
            pthread_create(&send_thread2, NULL, send_request_for_move2, NULL);
            pthread_create(&receive_thread2, NULL, receive_move2, NULL);

            pthread_join(send_thread2, NULL);
            pthread_join(receive_thread2, NULL);

            if (player2_winner_status == 1)
            {
                send_result(player1_socket_fd, player2_index + 1, 0);
                send_result(player2_socket_fd, player2_index + 1, 0);
                player1_winner_status=-1;
                player2_winner_status=-1;
                break;
            }
            else if (player2_winner_status == 0)
            {
                send_result(player1_socket_fd, -1, 1);
                send_result(player2_socket_fd, -1, 1);
                player1_winner_status=-1;
                player2_winner_status=-1;
                break;
            }
            else
            {
                send_updated_board(player2_socket_fd);
            }
        }
        game_continue1 = check_client_willing_to_play(player1_socket_fd);
        game_continue2 = check_client_willing_to_play(player2_socket_fd);
        if (game_continue1 == 0 && game_continue2 == 0)
        {
            printf("Game ends\n");
            break;
        }
        else if (game_continue1 == 1 && game_continue2 == 0)
        {
            char buffer[MAX_LEN];
            memset(buffer, 0, MAX_LEN);
            sprintf(buffer, "Player 2 is not willing to continue\n");
            send(player1_socket_fd, buffer, sizeof(buffer), 0);
            printf("Game ends\n");
            break;
        }
        else if (game_continue1 == 0 && game_continue2 == 1)
        {
            char buffer[MAX_LEN];
            memset(buffer, 0, MAX_LEN);
            sprintf(buffer, "Player 1 is not willing to continue\n");
            send(player2_socket_fd, buffer, sizeof(buffer), 0);
            printf("Game ends\n");
            break;
        }
        else
        {
            char buffer[MAX_LEN];
            memset(buffer, 0, MAX_LEN);
            sprintf(buffer, "Both players are willing to continue\n");
            send(player1_socket_fd, buffer, sizeof(buffer), 0);
            send(player2_socket_fd, buffer, sizeof(buffer), 0);
            printf("Game continue\n");
        }
    }
    close(server_socket_fd);
    return 0;
}