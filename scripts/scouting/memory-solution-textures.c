// Exploratory scout: present storage rule and present retrieval law, but each
// training word is held on its own background phase texture. Nothing here is cited.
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
static int texkind=0;
static double tex(int m,int i){int x=i%NX,y=i/NX; if(y%2)return 0;
  if(texkind==0){ if(m==0)return sin(2*M_PI*x/16.0); if(m==1)return sin(4*M_PI*x/16.0); if(m==2)return sin(8*M_PI*x/16.0); return sin(M_PI*y/4.0);} 
  if(texkind==1){ // x-sinusoid times a row sign pattern (Walsh in y), four orthogonal choices
    static const int k[4]={1,1,2,2}; static const int sgn[4][4]={{1,1,1,1},{1,-1,1,-1},{1,1,-1,-1},{1,-1,-1,1}}; return sgn[m][y/2]*sin(2*M_PI*k[m]*x/16.0);} 
  return 0;}
static int M=4; static double cw[4][N], sw[4][N]; static double gain; static int active[N];
static void vel(const double*a,double*v){
  double Cr[4],Ci[4],Sr[4],Si[4];
  for(int m=0;m<M;m++){Cr[m]=Ci[m]=Sr[m]=Si[m]=0;for(int i=0;i<N;i++){if(!active[i])continue;double c=cos(a[i]),s=sin(a[i]);Cr[m]+=cw[m][i]*c;Ci[m]+=cw[m][i]*s;Sr[m]+=sw[m][i]*c;Si[m]+=sw[m][i]*s;}}
  for(int i=0;i<N;i++){ if(!active[i]){v[i]=0;continue;} double fr=0,fi=0;
    for(int m=0;m<M;m++){fr+=(cw[m][i]*Cr[m]+sw[m][i]*Sr[m])/M; fi+=(cw[m][i]*Ci[m]+sw[m][i]*Si[m])/M;}
    v[i]=gain/N*(cos(a[i])*fi-sin(a[i])*fr);}
}
static void run(const char*cue,int res,char*out,double T){
  double a[N],v[N],mid[N]; prepare(cue,a); double dt=1.0/res;
  for(int s=0;s<(int)(T*res);s++){vel(a,v);for(int i=0;i<N;i++)mid[i]=a[i]+0.5*dt*v[i];vel(mid,v);for(int i=0;i<N;i++)a[i]+=dt*v[i];}
  for(int b=0;b<16;b++){double sc=sin(a[center(b)]-a[0]);out[b]=sc>1e-6?'1':(sc<-1e-6?'0':'?');} out[16]=0;
}
int main(int argc,char**argv){
  // args: eps gain res words schedule texkind [nobg] [verbose]
  double eps=atof(argv[1]);gain=atof(argv[2]);int res=atoi(argv[3]);texkind=atoi(argv[6]);int nobg=argc>7?atoi(argv[7]):0;
  char words[4][32];FILE*f=fopen(argv[4],"r");for(int m=0;m<4;m++)fscanf(f,"%s",words[m]);fclose(f);
  double a[N];for(int i=0;i<N;i++)active[i]=1;
  if(nobg){for(int i=0;i<N;i++){int y=i/NX; if(y%2==0)active[i]= (i==0);} }
  for(int m=0;m<4;m++){prepare(words[m],a);for(int i=0;i<N;i++){double t=a[i]+eps*tex(m,i);sw[m][i]=sin(t);cw[m][i]=cos(t);}}
  int ok=0,tot=0;char out[32];
  f=fopen(argv[5],"r");char id[16],tgt[32],lab[32];
  while(fscanf(f,"%s %s %s",id,tgt,lab)==3){char cue[32];for(int b=0;b<16;b++)cue[b]=lab[b]=='M'?'?':(lab[b]=='F'?(tgt[b]=='1'?'0':'1'):tgt[b]);cue[16]=0;
    run(cue,res,out,40);tot++;int hit=!strcmp(out,tgt);ok+=hit; if(argc>8)printf("%s %s %s %s %s\n",id,tgt,cue,out,hit?"ok":"MISS");}
  fclose(f);int clean=0;for(int m=0;m<4;m++){run(words[m],res,out,40);clean+=!strcmp(out,words[m]);}
  printf("eps=%g gain=%g res=%d tex=%d nobg=%d exact=%d/%d clean=%d/4\n",eps,gain,res,texkind,nobg,ok,tot,clean);
  return 0;}
