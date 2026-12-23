#ifndef DATABASE_H
#define DATABASE_H
#include "../algorithms/algorithms.h"
int db_init(const char*path); int db_save_transaction(Transaction*t,int id); int db_delete_transaction(int id); void db_transactions_json(char*out,int cap); void db_dashboard_json(char*out,int cap); void db_budgets_json(char*out,int cap); void db_save_budget(const char*c,double a);void db_analytics_json(char*out,int cap);void db_insights_json(char*out,int cap);
#endif
