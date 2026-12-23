#include "algorithms.h"
/* Greedily prioritize the single category with the largest over-budget amount. O(k) time, O(1) space. */
int greedy_largest_overage(const BudgetCandidate *items,int n){int best=-1;for(int i=0;i<n;i++)if(items[i].overage>0&&(best<0||items[i].overage>items[best].overage))best=i;return best;}
