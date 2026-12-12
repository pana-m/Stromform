#include "SFMath.h"
#include <ctype.h>
#include <stdlib.h>
#include <math.h>
#include <string.h>

typedef struct { const char *at; bool valid, degrees; } Parser;
static double sum(Parser *p);
static void space(Parser *p) { while (*p->at==' ') ++p->at; }
static bool take(Parser *p, char c) {
    space(p);
    if (*p->at != c) return false;
    ++p->at;
    return true;
}
static double factor(Parser *p);
static double function(Parser *p, const char *name, double x) {
    double angle=p->degrees?x*M_PI/180.:x;
    double scale=p->degrees?180./M_PI:1.;
    if(!strcmp(name,"sin")) return sin(angle);
    if(!strcmp(name,"cos")) return cos(angle);
    if(!strcmp(name,"tan")) return fabs(cos(angle))<1e-14?NAN:tan(angle);
    if(!strcmp(name,"asin")) return asin(x)*scale;
    if(!strcmp(name,"acos")) return acos(x)*scale;
    if(!strcmp(name,"atan")) return atan(x)*scale;
    if(!strcmp(name,"sqrt")) return sqrt(x);
    if(!strcmp(name,"log")) return log10(x);
    if(!strcmp(name,"ln")) return log(x);
    return NAN;
}
static double factor(Parser *p) {
    space(p);
    if(take(p,'-')) return -factor(p);
    if(take(p,'+')) return factor(p);
    double x=0;
    if(take(p,'(')) {
        x=sum(p);
        if(!take(p,')')) p->valid=false;
    } else if(!strncmp(p->at,"pi",2)) {
        p->at+=2;
        x=M_PI;
    } else if(take(p,'e')) {
        x=M_E;
    } else if(isalpha((unsigned char)*p->at)) {
        char name[6]={0};
        size_t k=0;
        while(k<5 && isalpha((unsigned char)*p->at)) name[k++]=*p->at++;
        if(!take(p,'(')) {p->valid=false;return 0;}
        double arg=sum(p);
        if(!take(p,')')) p->valid=false;
        x=function(p,name,arg);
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
    if(!isfinite(x)) p->valid=false;
    if(take(p,'^')) {
        double power=factor(p);
        if(x==0 && power==0) p->valid=false;
        x=pow(x,power);
    }
    if(!isfinite(x))p->valid=false;
    return x;
}
static double ratio(Parser *p) {
    double x=factor(p);
    if(take(p,':')){
        double d=factor(p);
        if(d==0) p->valid=false;
        else x/=d;
    }
    return x;
}
static double product(Parser *p) {
    double x=ratio(p);
    while(p->valid) {
        if(take(p,'*')) x*=ratio(p);
        else if(take(p,'/')) {
            double divisor=ratio(p);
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
bool SFScientific(const char *expression,bool degrees,double *result) {
    if(!expression || !result) return false;
    size_t n=strlen(expression);
    if(!n || n>220) return false;
    char buf[221];
    for(size_t i=0;i<=n;i++) buf[i]=expression[i]==','?'.':expression[i];
    Parser p={buf,true,degrees};
    double x=sum(&p);space(&p);
    if(!p.valid || *p.at || !isfinite(x)) return false;
    *result=x==0 ? 0:x;
    return true;
}

bool SFEvaluate(const char *expression,double *result) {
    return SFScientific(expression,true,result);
}
// Continued fractions recover simple ratios from the unrounded numeric result.
bool SFFraction(double value,long long *numerator,long long *denominator) {
    if(!isfinite(value)||fabs(value)>1e10||!numerator||!denominator)return false;
    double target=fabs(value),x=target;
    long long a=0,b=1,c=1,d=0;
    for(int i=0;i<32 && x<1e11;i++){
        double whole=floor(x);
        if(whole*d+b>1000000 || whole*c+a>9e15)break;
        long long n=(long long)whole*c+a, q=(long long)whole*d+b;
        if(fabs((double)n/q-target)<=1e-13*fmax(1,target) && (n || value==0)){
            *numerator=value<0?-n:n;*denominator=q;return true;
        }
        if(x==whole)break;
        a=c;b=d;c=n;d=q;x=1/(x-whole);
    }
    return false;
}
