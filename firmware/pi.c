#include "pi.h"

void pi_init(pi_ctrl_t *c, float kp, float ki, float ts, float out_max)
{
    c->kp = kp;
    c->ki = ki;
    c->ts = ts;
    c->out_max = out_max;
    c->integ = 0.0f;
}

float pi_update(pi_ctrl_t *c, float ref, float meas)
{
    float e = ref - meas;
    float raw = c->kp * e + c->integ;
    float out = raw;

    if (out >  c->out_max) out =  c->out_max;
    if (out < -c->out_max) out = -c->out_max;

    /* интегратор с защитой от насыщения (back-calculation) */
    c->integ += c->ki * c->ts * e + (out - raw) * c->ts * c->ki / c->kp;
    return out;
}
