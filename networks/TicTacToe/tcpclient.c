#include "headers.h"

void convert_board_string_to_array(const char *board_string, char *board)
{
    // Initialize the board array with empty characters
    memset(board, '~', 9);

    // Temporary string to hold characters from the board string
    int index = 0;
    for (int i = 0; board_string[i] != '\0'; i++)
    {
        // Check if the character is a valid board character (e.g., X, O, or space)
        if (board_string[i] == 'X' || board_string[i] == 'O' || board_string[i] == '~')
        {
            // Store the character in the board array
            board[index++] = board_string[i];
        }
        // Stop if we have filled the board
        if (index >= 9)
        {
            break;
        }
    }
}

int if_valid_move(char *buffer, char *board)
{
    int move = atoi(buffer) - 1;

    if (move >= 0 && move < 9 && board[move] == '~')
    {
        return 1;
    }
    return 0;
}

int check_client_willing_to_play(int server_socket_fd)
{
    char buffer[MAX_LEN]; // message sent from client to server
    memset(buffer, 0, MAX_LEN);
    recv(server_socket_fd, buffer, sizeof(buffer), 0);
    printf("Message: %s\n", buffer);
    memset(buffer, 0, MAX_LEN);
    printf("Give input as 'Y'(yes) or 'N'(no):");
    fgets(buffer, sizeof(buffer), stdin);
    buffer[strcspn(buffer, "\n")] = 0;
    send(server_socket_fd, buffer, strlen(buffer), 0);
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
    int server_socket_fd;
    struct sockaddr_in server_address;

    char server_ip[100];
    FILE *file = fopen("server_ip.txt", "r");
    if (file == NULL)
    {
        printf("Error: Could not open file to read IP\n");
        exit(1);
    }

    // Read the IP address from the file
    fgets(server_ip, sizeof(server_ip), file);
    fclose(file);

    server_socket_fd = socket(AF_INET, SOCK_STREAM, 0);
    if (server_socket_fd == -1)
    {
        printf("Socket creation failed.");
        exit(0);
    }

    bzero(&server_address, sizeof(server_address));

    server_address.sin_family = AF_INET;
    // server_address.sin_addr.s_addr = inet_addr("127.0.0.1");
    server_address.sin_port = htons(PORT_NUMBER);
    if (inet_pton(AF_INET, "127.0.0.1", &server_address.sin_addr) <= 0)
    {
        if (inet_pton(AF_INET, server_ip, &server_address.sin_addr) <= 0)
        {
            printf("Invalid IP address or Address not supported\n");
            return -1;
        }
    }

    int value1 = connect(server_socket_fd, (struct sockaddr *)&server_address, sizeof(server_address));
    if (value1 != 0)
    {
        printf("Connection with server failed.");
        exit(0);
    }

    int check_flag = 1;
    // int check_flag = check_client_willing_to_play(server_socket_fd);
    // if (check_flag == 0)
    // {
    //     exit(0);
    // }
    // memset(buffer, 0, MAX_LEN);
    // recv(server_socket_fd, buffer, sizeof(buffer), 0);
    // if (strstr(buffer, "are willing") != NULL)
    // {
    //     printf("%s\n", buffer);
    // }
    // else if(strstr(buffer, "not willing") != NULL)
    // {
    //     printf("%s\n", buffer);
    //     exit(0);
    // }
    while (check_flag == 1)
    {
        char buffer[MAX_LEN]; // message sent from client to server
        char board[9];
        char board_string[MAX_LEN];
        while (1)
        {
            int bytes_sent_status;
            // Receiving the board from the server
            memset(board_string, 0, MAX_LEN);
            recv(server_socket_fd, board_string, sizeof(board_string), 0);

            if (strstr(board_string, "wins") != NULL)
            {

                printf("Message: %s\n", board_string);
                memset(buffer, 0, MAX_LEN);
                recv(server_socket_fd, buffer, sizeof(buffer), 0);
                printf("Board State: %s\n", buffer);
                break;
            }
            else if (strstr(board_string, "draw") != NULL)
            {

                printf("Message: %s\n", board_string);
                memset(buffer, 0, MAX_LEN);
                recv(server_socket_fd, buffer, sizeof(buffer), 0);
                printf("Board State: %s\n", buffer);
                break;
            }
            else
            {
                printf("Board State: %s\n", board_string);
                convert_board_string_to_array(board_string, board);

                // Receiving prompt to enter the move
                memset(buffer, 0, MAX_LEN);
                recv(server_socket_fd, buffer, sizeof(buffer), 0);
                printf("Message:  %s\n", buffer);
            }

            if (strstr(buffer, "Enter move") != NULL)
            {
                memset(buffer, 0, MAX_LEN);
                fgets(buffer, sizeof(buffer), stdin);
                buffer[strcspn(buffer, "\n")] = 0;

                int valid_flag = if_valid_move(buffer, board);

                while (valid_flag == 0)
                {
                    memset(buffer, 0, MAX_LEN);
                    printf("Invalid move. Enter move again from (1-9): ");
                    fgets(buffer, sizeof(buffer), stdin);
                    buffer[strcspn(buffer, "\n")] = 0;
                    valid_flag = if_valid_move(buffer, board);
                    if (valid_flag == 1)
                    {
                        break;
                    }
                }
                if (valid_flag == 1)
                {
                    send(server_socket_fd, buffer, strlen(buffer), 0);
                    memset(buffer, 0, MAX_LEN);
                    recv(server_socket_fd, buffer, sizeof(buffer), 0);
                    if (strstr(buffer, "wins") != NULL)
                    {

                        printf("Message: %s\n", buffer);
                        memset(buffer, 0, MAX_LEN);
                        recv(server_socket_fd, buffer, sizeof(buffer), 0);
                        printf("Board State: %s\n", buffer);
                        break;
                    }
                    else if (strstr(buffer, "draw") != NULL)
                    {

                        printf("Message: %s\n", buffer);
                        memset(buffer, 0, MAX_LEN);
                        recv(server_socket_fd, buffer, sizeof(buffer), 0);
                        printf("Board State: %s\n", buffer);
                        break;
                    }
                    else
                    {
                        printf("Updated board: %s\n", buffer);
                    }
                }
            }
            else if (strstr(buffer, "wins") != NULL || strstr(buffer, "draw") != NULL)
            {
                break;
            }
        }
        check_flag = check_client_willing_to_play(server_socket_fd);
        if (check_flag == 0)
        {
            break;
        }
        memset(buffer, 0, MAX_LEN);
        recv(server_socket_fd, buffer, sizeof(buffer), 0);
        printf("%s",buffer);
        if (strstr(buffer, "not willing") != NULL)
        {
            break;
        }
        // else if (strstr(buffer, "are willing") != NULL)
        // {
        //     continue;
        // }
    }

    close(server_socket_fd);
    return 0;
}