// Exploratory scout (outside the repository; nothing here is cited as a figure).
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <math.h>
#define NX 16
#define NY 8
#define N 128
static int center(int b){return 2+4*(b%4)+NX*(1+2*(b/4));}
static double axisd(int n,int a,int b){int d=abs(a-b); if(n-d<d)d=n-d; return (double)d/n;}
static double dist2(int a,int b){double x=axisd(NX,a%NX,b%NX),y=axisd(NY,a/NX,b/NX);return x*x+y*y;}
static double bump(double s){return s<1?exp(-s/(1-s)):0;}
static void prepare(const char*w,double*a){for(int i=0;i<N;i++)a[i]=0;for(int b=0;b<16;b++){if(w[b]=='?')continue;double ang=(w[b]=='1')?M_PI/2:-M_PI/2;for(int i=0;i<N;i++)a[i]+=ang*bump(64*dist2(i,center(b)));}}
static int M=4; static double cw[N], sw[4][N]; static int mode; // mode 0: grid128 full field; 1: centres only
static double beta, gain; static int active[N]; static double W[N][N], strength=0, lag=0;
static void vel(const double*a,double*v,double*pout){
  double Cr=0,Ci=0,Sr[4],Si[4],J[4];
  for(int i=0;i<N;i++){ if(!active[i])continue; Cr+=cw[i]*cos(a[i]);Ci+=cw[i]*sin(a[i]);}
  double mx=-1e300;
  for(int m=0;m<M;m++){Sr[m]=Si[m]=0;for(int i=0;i<N;i++){if(!active[i])continue;Sr[m]+=sw[m][i]*cos(a[i]);Si[m]+=sw[m][i]*sin(a[i]);}
    J[m]=(Sr[m]*Sr[m]+Si[m]*Si[m])/((double)N*N); if(J[m]>mx)mx=J[m];}
  double p[4],Z=0; for(int m=0;m<M;m++){p[m]=exp(beta*(J[m]-mx));Z+=p[m];} for(int m=0;m<M;m++){p[m]/=Z; if(pout)pout[m]=p[m];}
  for(int i=0;i<N;i++){ if(!active[i]){v[i]=0;continue;}
    double fr=cw[i]*Cr, fi=cw[i]*Ci;
    for(int m=0;m<M;m++){fr+=p[m]*sw[m][i]*Sr[m]; fi+=p[m]*sw[m][i]*Si[m];}
    v[i]=gain/N*(cos(a[i])*fi-sin(a[i])*fr);}
  if(strength!=0){for(int i=0;i<N;i++){double t=0;for(int j=0;j<N;j++){if(W[i][j]!=0)t+=W[i][j]*sin(a[j]-a[i]-lag);}v[i]+=strength*t;}}
}
static void run(const char*cue,int res,char*out,double*aout){
  double a[N],v[N],mid[N]; prepare(cue,a); double dt=1.0/res;
  for(int s=0;s<40*res;s++){vel(a,v,0);for(int i=0;i<N;i++)mid[i]=a[i]+0.5*dt*v[i];vel(mid,v,0);for(int i=0;i<N;i++)a[i]+=dt*v[i];}
  for(int b=0;b<16;b++){double sc=sin(a[center(b)]-a[0]);out[b]=sc>1e-6?'1':(sc<-1e-6?'0':'?');} out[16]=0; if(aout)memcpy(aout,a,sizeof a);
}
int main(int argc,char**argv){
  // args: mode beta gain res words schedule
  mode=atoi(argv[1]);beta=atof(argv[2]);gain=atof(argv[3]);int res=atoi(argv[4]);
  char words[4][32];FILE*f=fopen(argv[5],"r");for(int m=0;m<4;m++)fscanf(f,"%s",words[m]);fclose(f);
  double a[N];
  if(argc>8){strength=atof(argv[8]);lag=atof(argv[9]);double mass=0;for(int j=0;j<N;j++)mass+=bump(16*dist2(0,j));for(int i=0;i<N;i++)for(int j=0;j<N;j++)W[i][j]=bump(16*dist2(i,j))/mass;}
  for(int i=0;i<N;i++)active[i]=1;
  if(mode==1){for(int i=0;i<N;i++)active[i]=0;for(int b=0;b<16;b++)active[center(b)]=1;}
  for(int m=0;m<4;m++){prepare(words[m],a);for(int i=0;i<N;i++){sw[m][i]=sin(a[i]);cw[i]=cos(a[i]);}}
  if(mode==1){for(int i=0;i<N;i++)cw[i]=0;}
  int ok=0,tot=0;char out[32];
  f=fopen(argv[6],"r");char id[16],tgt[32],lab[32];
  while(fscanf(f,"%s %s %s",id,tgt,lab)==3){char cue[32];for(int b=0;b<16;b++)cue[b]=lab[b]=='M'?'?':(lab[b]=='F'?(tgt[b]=='1'?'0':'1'):tgt[b]);cue[16]=0;
    run(cue,res,out,0);tot++;int hit=!strcmp(out,tgt);ok+=hit; if(argc>7&&argv[7][0]=='v')printf("%s %s %s %s %s\n",id,tgt,cue,out,hit?"ok":"MISS");}
  fclose(f);int clean=0;for(int m=0;m<4;m++){run(words[m],res,out,0);clean+=!strcmp(out,words[m]);}
  printf("mode=%d beta=%g gain=%g res=%d  exact=%d/%d clean=%d/4\n",mode,beta,gain,res,ok,tot,clean);
  return 0;}
