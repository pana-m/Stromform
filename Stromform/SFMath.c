#include "SFMath.h"
#include <ctype.h>
#include <stdlib.h>
#include <math.h>
#include <string.h>

typedef struct { const char *at; bool valid; } Parser;
static double sum(Parser *p);
static void space(Parser *p) { while (*p->at==' ') ++p->at; }
static bool take(Parser *p, char c) {
    space(p);
    if (*p->at != c) return false;
    ++p->at;
    return true;
}
static double factor(Parser *p) {
    space(p);
    double x=0;
    if (take(p,'-')) return -factor(p);
    if (take(p,'+')) return factor(p);
    if (take(p,'(')) {
        x=sum(p);
        if (!take(p,')')) p->valid=false;
    } else if (strncmp(p->at,"sqrt(",5)==0) {
        p->at+=5;
        x=sum(p);
        if (!take(p,')') || x<0) p->valid=false;
        else x=sqrt(x);
    } else {
        const char *start=p->at;
        while (isdigit((unsigned char)*p->at)) ++p->at;
        if (*p->at=='.') {
            ++p->at;
            while (isdigit((unsigned char)*p->at)) ++p->at;
        }
        if (*p->at=='e'||*p->at=='E') {
            ++p->at;
            if (*p->at=='-'||*p->at=='+') ++p->at;
            while (isdigit((unsigned char)*p->at)) ++p->at;
        }
        char *end=NULL;
        x=strtod(start,&end);
        if (end==start || end!=p->at) p->valid=false;
    }
    while(take(p,'%')) x/=100;
    return x;
}
static double product(Parser *p) {
    double x=factor(p);
    while(p->valid) {
        if(take(p,'*')) x*=factor(p);
        else if(take(p,'/')) {
            double divisor=factor(p);
            if(divisor==0) p->valid=false;
            else x/=divisor;
        } else break;
    }
    return x;
}
static double sum(Parser *p) {
    double x=product(p);
    while(p->valid) {
        if(take(p,'+')) x+=product(p);
        else if(take(p,'-')) x-=product(p);
        else break;
    }
    return x;
}
bool SFEvaluate(const char *expression,double *result) {
    if(!expression || !result) return false;
    size_t n=strlen(expression);
    if(!n || n>220) return false;
    char buf[221];
    for(size_t i=0;i<=n;i++) buf[i]=expression[i]==','?'.':expression[i];
    Parser p={buf,true};
    double x=sum(&p);space(&p);
    if(!p.valid || *p.at || !isfinite(x)) return false;
    *result=x==0 ? 0:x;
    return true;
}
