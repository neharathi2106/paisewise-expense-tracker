#include "algorithms.h"
#include <stdlib.h>
static int less(Transaction a,Transaction b,int amount){if(amount)return a.amount<b.amount;return a.date[0]&&b.date[0]?__builtin_strcmp(a.date,b.date)<0:a.id<b.id;}
static void sort(Transaction*a,Transaction*t,int l,int r,int mode){if(r-l<2)return;int m=(l+r)/2;sort(a,t,l,m,mode);sort(a,t,m,r,mode);int i=l,j=m,k=l;while(i<m&&j<r)t[k++]=less(a[i],a[j],mode)?a[i++]:a[j++];while(i<m)t[k++]=a[i++];while(j<r)t[k++]=a[j++];for(i=l;i<r;i++)a[i]=t[i];}
void merge_sort_transactions(Transaction*a,int n,int by_amount){if(n<2)return;Transaction*t=malloc(sizeof(*t)*n);if(t){sort(a,t,0,n,by_amount);free(t);}}
