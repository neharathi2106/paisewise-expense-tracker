CC=clang
CFLAGS=-std=c11 -Wall -Wextra -O2
all: paisewise-server
paisewise-server: server.c database.c ../algorithms/merge_sort.c ../algorithms/search.c ../algorithms/greedy_budget.c ../algorithms/knapsack.c
	$(CC) $(CFLAGS) -o $@ server.c database.c ../algorithms/merge_sort.c ../algorithms/search.c ../algorithms/greedy_budget.c ../algorithms/knapsack.c -lsqlite3
clean:
	rm -f paisewise-server
