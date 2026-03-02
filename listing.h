// CMSC 430 Compiler Theory and Design
// Melissa Mandyck
// Project 4 
// UMGC CITE
// Spring 2026

// This file contains the function prototypes for the functions that produce the 
// compilation listing

#ifndef LISTING_H
#define LISTING_H

#include <string>
using std::string;

enum ErrorCategories {LEXICAL, SYNTAX, GENERAL_SEMANTIC, DUPLICATE_IDENTIFIER,
	UNDECLARED};

void firstLine();
void nextLine();
int lastLine();
void appendError(ErrorCategories errorCategory, string message);

#endif