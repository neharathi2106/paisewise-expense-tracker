#include "algorithms.h"
#include <stdlib.h>
/* 0/1 knapsack: maximize expense savings under an integer-rupee cut cap. O(nW) time and space. */
int knapsack_select(const KnapsackItem *items,int n,int capacity,int *selected){if(!items||!selected||n<0||n>40||capacity<0||capacity>50000)return -1;int cols=capacity+1;int *dp=calloc((size_t)(n+1)*cols,sizeof(int));if(!dp)return -1;for(int i=1;i<=n;i++){int w=items[i-1].cost,v=items[i-1].savings;for(int c=0;c<=capacity;c++){int best=dp[(i-1)*cols+c];if(w<=c&&dp[(i-1)*cols+c-w]+v>best)best=dp[(i-1)*cols+c-w]+v;dp[i*cols+c]=best;}}for(int i=0;i<n;i++)selected[i]=0;int c=capacity;for(int i=n;i>0;i--){if(dp[i*cols+c]!=dp[(i-1)*cols+c]){selected[i-1]=1;c-=items[i-1].cost;}}int score=dp[n*cols+capacity];free(dp);return score;}
