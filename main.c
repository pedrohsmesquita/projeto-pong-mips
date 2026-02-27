
#include "raylib.h"
#include "mover.h"
#include <stdlib.h>

#define LARGURA_RAQUETE 16
#define ALTURA_RAQUETE 80
#define LARGURA_TELA 768
#define ALTURA_TELA 512
#define LARGURA_BOLA 16
#define ALTURA_BOLA 16

void desenharRaquete(int jogador, int x);
void desenharBordas();
void desenhaMeio();
void desenharBola(int bola);
void desenharPontuacao(int j, int px);

int main(void) {
    float dt;
    processoMars(NULL, NULL, NULL, 0.f);    // INICIALIZAR JVM PARA O MARS
    InitWindow(LARGURA_TELA, ALTURA_TELA, "PONG (Assembly MIPS)");

    SetTargetFPS(60);
    int j1 = ALTURA_TELA / 2 - ALTURA_RAQUETE / 2;
    int j2 = ALTURA_TELA / 2 - ALTURA_RAQUETE / 2;
    int bola = (ALTURA_TELA / 2 - ALTURA_BOLA / 2) << 10 | (LARGURA_TELA / 2 - LARGURA_BOLA / 2);
    while (!WindowShouldClose())
    {
        dt = GetFrameTime();
        if (IsKeyDown(KEY_UP))
            j1 = j1 | 0x00000400;
        else if (IsKeyDown(KEY_DOWN))
            j1 = j1 | 0x00000800;

        if (IsKeyDown(KEY_W))
            j2 = j2 | 0x00000400;
        else if (IsKeyDown(KEY_S))
            j2 = j2 | 0x00000800;

        processoMars(&bola, &j1, &j2, dt);

        BeginDrawing();
            ClearBackground(BLACK);
            desenhaMeio();
            desenharPontuacao(j1, 464);
            desenharPontuacao(j2, 304);
            desenharRaquete(j1, 718);
            desenharRaquete(j2, 50);
            desenharBola(bola);
            desenharBordas();
        EndDrawing();
    }

    CloseWindow();

    return 0;
}

void desenharRaquete(int jogador, int x) {
    DrawRectangle(x, jogador & 0x3FF, LARGURA_RAQUETE, ALTURA_RAQUETE, WHITE);
}

void desenharBordas() {
    DrawRectangle(0, 0, LARGURA_TELA, 16, LIGHTGRAY);
    DrawRectangle(0, ALTURA_TELA - 16, LARGURA_TELA, 16, LIGHTGRAY);
}

void desenharBola(int bola) {
    DrawRectangle(bola & 0x000003FF, (bola & 0x000FFC00) >> 10, LARGURA_BOLA, ALTURA_BOLA, WHITE);
}

void desenhaMeio() {
    const int LARGURA_LISTA = 16;
    const int ALTURA_LISTA = 46;
    const int x = LARGURA_TELA / 2 - LARGURA_LISTA / 2;

    for (int y = 16; y < ALTURA_TELA; y += 62)
        DrawRectangle(x, y, LARGURA_LISTA, ALTURA_LISTA, LIGHTGRAY);
}

void desenharPontuacao(int j, int px) {
    char pontuacao[4];

    sprintf(pontuacao, "%d", (j >> 12) & 0xFF);
    DrawText(pontuacao, px, 64, 32, WHITE);
}
