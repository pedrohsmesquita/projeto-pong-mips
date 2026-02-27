#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#ifdef _WIN32
    #include <windows.h>
#else
    #include <unistd.h>
    #include <sys/types.h>
    #include <signal.h>
#endif

void processoMars(int *b, int *j1, int *j2, float dt) {

#ifdef _WIN32
    static HANDLE hStdinWrite = NULL;
    static HANDLE hStdoutRead = NULL;
    static PROCESS_INFORMATION pi;
#else
    static int pipe_in[2]  = {-1, -1};
    static int pipe_out[2] = {-1, -1};
    static pid_t child_pid = -1;
#endif

    static int initialized = 0;

    if (!initialized) {
#ifdef _WIN32
        HANDLE hStdinRead, hStdoutWrite;
        SECURITY_ATTRIBUTES sa;
        STARTUPINFO si;

        sa.nLength = sizeof(SECURITY_ATTRIBUTES);
        sa.bInheritHandle = TRUE;
        sa.lpSecurityDescriptor = NULL;

        CreatePipe(&hStdinRead, &hStdinWrite, &sa, 0);
        CreatePipe(&hStdoutRead, &hStdoutWrite, &sa, 0);

        SetHandleInformation(hStdinWrite, HANDLE_FLAG_INHERIT, 0);
        SetHandleInformation(hStdoutRead, HANDLE_FLAG_INHERIT, 0);

        ZeroMemory(&si, sizeof(si));
        si.cb = sizeof(si);
        si.hStdInput  = hStdinRead;
        si.hStdOutput = hStdoutWrite;
        si.hStdError  = hStdoutWrite;
        si.dwFlags |= STARTF_USESTDHANDLES;

        ZeroMemory(&pi, sizeof(pi));

        if (!CreateProcess(
            NULL,
            "java -jar mars.jar nc .\\main.asm",
            NULL, NULL, TRUE, 0, NULL, NULL,
            &si, &pi
        )) {
            fprintf(stderr, "Erro ao criar processo (%lu)\n", GetLastError());
            exit(1);
        }

        CloseHandle(hStdinRead);
        CloseHandle(hStdoutWrite);

#else
        pipe(pipe_in);
        pipe(pipe_out);

        child_pid = fork();
        if (child_pid == 0) {
            dup2(pipe_in[0],  STDIN_FILENO);
            dup2(pipe_out[1], STDOUT_FILENO);
            dup2(pipe_out[1], STDERR_FILENO);

            close(pipe_in[1]);
            close(pipe_out[0]);

            execlp("java", "java", "-jar", "mars.jar", "nc", "./main.asm", NULL);

            fprintf(stderr, "Erro ao executar MARS\n");
            exit(1);
        }

        close(pipe_in[0]);
        close(pipe_out[1]);

        if (child_pid < 0) {
            fprintf(stderr, "Erro ao criar processo filho\n");
            exit(1);
        }
#endif
        initialized = 1;
    }

    if (b == NULL) return;

    char input[100];
    sprintf(input, "%f\n%d\n%d\n%d\n", dt, *b, *j1, *j2);

#ifdef _WIN32
    DWORD bytesWritten, bytesRead;
    WriteFile(hStdinWrite, input, (DWORD)strlen(input), &bytesWritten, NULL);

    char buffer[256];
    int total = 0;
    while (1) {
        ReadFile(hStdoutRead, buffer + total, sizeof(buffer) - total - 1, &bytesRead, NULL);
        total += bytesRead;
        buffer[total] = '\0';
        if (strstr(buffer, "FIM\n"))
            break;
    }
#else
    write(pipe_in[1], input, strlen(input));

    char buffer[256];
    int total = 0;
    ssize_t bytesRead;
    while (1) {
        bytesRead = read(pipe_out[0], buffer + total, sizeof(buffer) - total - 1);
        if (bytesRead <= 0) break;
        total += bytesRead;
        buffer[total] = '\0';
        if (strstr(buffer, "FIM\n"))
            break;
    }
#endif

    sscanf(buffer, "%d\n%d\n%d\n", b, j1, j2);
}
