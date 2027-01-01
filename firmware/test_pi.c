/* Тест на ПК: тот же контур тока, что и в current_loop_discrete.m */
#include <stdio.h>
#include "pi.h"

int main(void)
{
    const float R = 2.1656f, L = 0.0025f, Ts = 1e-4f, wc = 3000.0f;
    float i = 0.0f;
    pi_ctrl_t c;

    pi_init(&c, L * wc, R * wc, Ts, 12.0f);
    for (int k = 0; k <= 100; k++) {
        float u = pi_update(&c, 4.0f, i);
        printf("%.6f,%.6f\n", i, u);
        i += Ts / L * (u - R * i);
    }
    return 0;
}
