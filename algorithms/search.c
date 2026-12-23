#include "algorithms.h"
int binary_search_id(Transaction*a,int n,int id){int l=0,r=n-1;while(l<=r){int m=l+(r-l)/2;if(a[m].id==id)return m;if(a[m].id<id)l=m+1;else r=m-1;}return -1;}
