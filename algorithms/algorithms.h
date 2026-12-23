#ifndef ALGORITHMS_H
#define ALGORITHMS_H
#include <stddef.h>
typedef struct {int id; double amount; char date[16],title[128],category[64],type[16],payment[40],description[256];} Transaction;
typedef struct {char category[64]; double overage;} BudgetCandidate;
typedef struct {char name[96]; int cost; int savings;} KnapsackItem;
void merge_sort_transactions(Transaction *a,int n,int by_amount);
int binary_search_id(Transaction *a,int n,int id);
int greedy_largest_overage(const BudgetCandidate *items,int n);
int knapsack_select(const KnapsackItem *items,int n,int capacity,int *selected);
#endif
