#include "headers.h"

int server_socket_fd;
struct sockaddr_in client_address;
socklen_t addr_len = sizeof(client_address);

typedef struct data_chunk
{
    char data[CHUNK_SIZE + 1];
    int sequence_number;
    int total_chunks;
    int acknowledgment_num;

} data_chunk;

int total_num_chunks;
data_chunk **chunk_array;

void send_ack(int sequence_num)
{
    char buffer[MAX_LEN];
    strcpy(buffer, "Ack:");
    char seqstr[MAX_LEN];
    sprintf(seqstr, "%d", sequence_num);
    strcpy(buffer + strlen(buffer), seqstr);
    sendto(server_socket_fd, buffer, MAX_LEN, 0, (struct sockaddr *)&client_address, addr_len);
}

data_chunk *make_data_chunk(char *data, int sequence_number, int ack_num, int total_chunks)
{
    data_chunk *data_chunk_ptr = malloc(sizeof(data_chunk));
    // memset(data_chunk_ptr, 0, sizeof(data_chunk));

    for (int j = 0; j < CHUNK_SIZE; j++)
    {
        data_chunk_ptr->data[j] = data[j];
    }
    data_chunk_ptr->sequence_number = sequence_number;
    data_chunk_ptr->total_chunks = total_chunks;
    data_chunk_ptr->acknowledgment_num = ack_num;
    data_chunk_ptr->sequence_number = sequence_number;
    return data_chunk_ptr;
}

data_chunk *split_buffer(char *buffer, int chunk_count)
{
    data_chunk *data_chunk_ptr = malloc(sizeof(data_chunk));
    for (int j = 0; j < CHUNK_SIZE; j++)
    {
        data_chunk_ptr->data[j] = buffer[j];
    }
    data_chunk_ptr->sequence_number = chunk_count;
    data_chunk_ptr->total_chunks = total_num_chunks;
    data_chunk_ptr->acknowledgment_num = 0;
    return data_chunk_ptr;
}

void *receive_data(void *args)
{
    while (1)
    {
        data_chunk chunk;
        char chunk_buffer[sizeof(data_chunk)];
        ssize_t bytes_recd = recvfrom(server_socket_fd, chunk_buffer, sizeof(data_chunk), 0, (struct sockaddr *)&client_address, &addr_len);

        if (bytes_recd == sizeof(data_chunk)) // Check whether valid chunk
        {
            memcpy(&chunk, chunk_buffer, sizeof(data_chunk));
        }
        else
        {
            continue;
        }
        if (strncmp(chunk_buffer, "Ack:", 4) == 0)
        {
            continue;
        }

        send_ack(chunk.sequence_number);

        if (chunk.sequence_number == -1) // reached end of data
        {
            if (chunk_array == NULL)
            {
                continue;
            }
            // Printing entire data
            total_num_chunks = chunk_array[0]->total_chunks;
            printf("Message received from client: ");
            for (int i = 0; i < total_num_chunks; i++)
            {

                printf("%s", chunk_array[i]->data);
            }
            printf("\n");
            bzero(chunk_buffer, sizeof(data_chunk));
            break;
        }
        else
        {
            if (chunk_array == NULL)
            {
                chunk_array = malloc(sizeof(data_chunk *) * chunk.total_chunks);
                for (int i = 0; i < chunk.total_chunks; i++)
                {
                    chunk_array[i] = malloc(sizeof(data_chunk));
                }
            }
            chunk_array[chunk.sequence_number] = make_data_chunk(chunk.data, chunk.sequence_number, 1, chunk.total_chunks);
        }
    }
    for (int i = 0; i < total_num_chunks; i++)
    {
        if (chunk_array[i] != NULL)
        {
            free(chunk_array[i]); // Free each individual chunk
        }
    }
    free(chunk_array); // Finally, free the chunk array itself
    chunk_array = NULL;
    return NULL;
}

int get_next_nonack_chunk(int initial_index)
{
    int nonack_chunk_index = -1; // returns -s if all chunks are acknowleged
    int num_ack_chunks = 0;
    for (int i = initial_index; i < total_num_chunks; i++)
    {

        if (chunk_array[i]->data == NULL || chunk_array[i]->acknowledgment_num == 0) // chunk is not acknowledged
        {
            nonack_chunk_index = i;

            return nonack_chunk_index;
        }
        else
        {
            num_ack_chunks++;
        }
        if (num_ack_chunks == total_num_chunks)
        {
            break;
        }
    }
    return nonack_chunk_index;
}

void recv_end_chunk()
{
    while (1)
    {
        char buffer[MAX_LEN];
        int bytes_recd = recvfrom(server_socket_fd, buffer, MAX_LEN, 0, (struct sockaddr *)&client_address, &addr_len);
        if (bytes_recd == -1 || bytes_recd == 0)
        {
            break;
        }
    }
}

int recv_acknowlegment()
{
    char buffer[MAX_LEN];
    recvfrom(server_socket_fd, buffer, MAX_LEN, 0, (struct sockaddr *)&client_address, &addr_len);
    int seq = atoi(buffer + 4);

    if (seq == -1) // if end chunk then the sequence_num=-1 and sequence_num=acknowledgment_num is how it is set
    {
        printf("Entire data has been successfully sent\n");
        return 1;
    }
    if (chunk_array[seq]->acknowledgment_num == 1)
    {
        return 0;
    }
    chunk_array[seq]->acknowledgment_num = 1;
    printf("Received acknowledgment for chunk sequence number %d\n", chunk_array[seq]->sequence_number);
    return 0;
}

void *send_data(void *args)
{
    while (1)
    {
        char buffer[MAX_LEN];
        memset(buffer, 0, MAX_LEN);
        printf("Message to be sent to client:");
        fgets(buffer, MAX_LEN, stdin);
        buffer[strcspn(buffer, "\n")] = 0;

        // Make data into chunks
        total_num_chunks = strlen(buffer) / CHUNK_SIZE;
        if (total_num_chunks * CHUNK_SIZE != strlen(buffer))
        {
            total_num_chunks++;
        }
        // Initialising the array
        chunk_array = malloc(sizeof(data_chunk *) * total_num_chunks);

        for (int i = 0; i < total_num_chunks; i++)
        {
            chunk_array[i] = malloc(sizeof(data_chunk));
        }
        int chunk_count = 0;

        for (int i = 0; i < strlen(buffer); i = i + CHUNK_SIZE)
        {
            chunk_array[chunk_count] = split_buffer(buffer + i, chunk_count);
            chunk_count++;
        }

        int current_chunk_index = 0;
        int check_sent_once = 0;

        time_t time_chunk_sent[total_num_chunks];
        time_t time_last_sent;
        // Sending data chunkwise
        int count = 0;
        while (get_next_nonack_chunk(0) != -1)
        {
            if (check_sent_once == 0)
            {
                count++;
                char chunk_buffer[sizeof(data_chunk)]; // As while sending or receving we send char buffers
                memcpy(chunk_buffer, chunk_array[current_chunk_index], sizeof(data_chunk));
                sendto(server_socket_fd, chunk_buffer, sizeof(data_chunk), 0, (struct sockaddr *)&client_address, addr_len);
                time_chunk_sent[current_chunk_index] = clock();
                time_last_sent = clock();
                printf("Chunk %s with sequence number %d sent\n", chunk_array[current_chunk_index]->data, chunk_array[current_chunk_index]->sequence_number);
            }

            // retransmissions
            time_t current_time = clock();
            for (int i = 0; i < total_num_chunks; i++)
            {

                if (time_chunk_sent[i] != 0 && (((double)(clock() - time_chunk_sent[i])) / CLOCKS_PER_SEC) > TIMEOUT_VALUE)
                {
                    recv_acknowlegment();
                    if (chunk_array[i]->acknowledgment_num == 0 && current_chunk_index<total_num_chunks)
                    {
                        char chunk_buffer[sizeof(data_chunk)]; // As while sending or receving we send char buffers
                        memcpy(chunk_buffer, chunk_array[current_chunk_index], sizeof(data_chunk));
                        sendto(server_socket_fd, chunk_buffer, sizeof(data_chunk), 0, (struct sockaddr *)&client_address, addr_len);
                        time_chunk_sent[i] = clock();
                    }
                }
            }
            if (check_sent_once == 0)
            {
                current_chunk_index++;

                if (current_chunk_index == chunk_array[current_chunk_index-1]->total_chunks)
                {
                    check_sent_once = 1;
                }
            }
            while ((double)(clock() - time_last_sent) / CLOCKS_PER_SEC < MIN_TIMEOUT)
            {
            }
        }
        // Make end chunk - in order to signal completion of data transmission
        data_chunk *end_chunk = malloc(sizeof(data_chunk));
        strcpy(end_chunk->data, "");
        end_chunk->acknowledgment_num = 0;

        end_chunk->sequence_number = -1;
        end_chunk->total_chunks = total_num_chunks;
        char chunk_buffer[sizeof(data_chunk)]; // As while sending or receving we send char buffers
        memcpy(chunk_buffer, end_chunk, sizeof(data_chunk));
        sendto(server_socket_fd, chunk_buffer, sizeof(data_chunk), 0, (struct sockaddr *)&client_address, addr_len);

        while (recv_acknowlegment() != 1)
        {
            memcpy(chunk_buffer, end_chunk, sizeof(data_chunk));
            sendto(server_socket_fd, chunk_buffer, sizeof(data_chunk), 0, (struct sockaddr *)&client_address, addr_len);
        }
        // Free Chunk array and break
        for (int i = 0; i < total_num_chunks; i++)
        {
            if (chunk_array[i] != NULL)
            {
                free(chunk_array[i]); // Free each individual chunk
            }
        }
        free(chunk_array); // Finally, free the chunk array itself
        chunk_array = NULL;
        break;
    }
    return NULL;
}

int main()
{
    server_socket_fd = socket(AF_INET, SOCK_DGRAM, 0); // SOCK_DGRAM implies scoket will be used for UDP
    if (server_socket_fd == -1)
    {
        printf("Server socket creation failed\n");
        exit(0);
    }

    bzero(&client_address, sizeof(client_address)); // initialises server addr to 0
    client_address.sin_family = AF_INET;            // specifies addr family of server is IPv4
    client_address.sin_addr.s_addr = INADDR_ANY;    // accept any connections in the network interface available on host
    client_address.sin_port = htons(PORT_NUMBER);   // sets port number for server

    int value1 = bind(server_socket_fd, (struct sockaddr *)&client_address, sizeof(client_address));
    if (value1 != 0)
    {
        printf("Socket binding failed\n");
        exit(0);
    }

    printf("Server started. Waiting for client....\n");

    char buffer[MAX_LEN];
    memset(buffer, 0, MAX_LEN);
    int bytes_recd = recvfrom(server_socket_fd, buffer, MAX_LEN, 0, (struct sockaddr *)&client_address, &addr_len);
    printf("Message received from client : %s\n", buffer);
    printf("Client connected\n");

    fcntl(server_socket_fd, F_SETFL, O_NONBLOCK);

    while (1)
    {
        send_data(NULL);
        recv_end_chunk();
        receive_data(NULL);
    }

    return 0;
}