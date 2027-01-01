#ifndef PI_H
#define PI_H

typedef struct {
    float kp, ki;      /* коэффициенты */
    float ts;          /* период управления, с */
    float out_max;     /* ограничение выхода +-out_max */
    float integ;       /* состояние интегратора */
} pi_ctrl_t;

void  pi_init(pi_ctrl_t *c, float kp, float ki, float ts, float out_max);
float pi_update(pi_ctrl_t *c, float ref, float meas);

#endif
