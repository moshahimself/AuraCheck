#include <stdio.h>
#include <stdlib.h>
#include <string.h>

int main(int argc, char **argv) {
    const int weight[] = {150,75,100,50,25,-101};
    const int threshold[] = {0,500,1000,1500,2500,4000,6000};
    const char *rank[] = {"Certified NPC","Aura Bankrupt","Background Character",
        "Decent Human","Main Character","Campus Celebrity","Aura Merchant","Final Boss"};
    int score = 1000, level = 0;
    if (argc != 7) {
        fprintf(stderr,"Usage: aura early invites dates workouts savings awkward\n");
        return 2;
    }
    for (int i=0; i<6; i++) {
        char *s = argv[i+1];
        if (!*s || strlen(s)>3 || strspn(s,"0123456789")!=strlen(s) || atoi(s)>100) {
            fprintf(stderr,"Enter six whole counts from 0 to 100.\n");
            return 2;
        }
        score += atoi(s)*weight[i];
    }
    while (level<7 && score>=threshold[level]) level++;
    printf("{\"score\":%d,\"rank\":\"%s\",\"status\":\"%s\",",score,rank[level],score>=1000?"PASS":"FAIL");
    if (level==7) puts("\"next\":null,\"gap\":0}");
    else printf("\"next\":\"%s\",\"gap\":%d}\n",rank[level+1],threshold[level]-score);
    return 0;
}
