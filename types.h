// CMSC 430 Compiler Theory and Design
// Melissa Mandyck
// Project 4 
// UMGC CITE
// Spring 2026

// This file contains type definitions and the function
// prototypes for the type checking functions

#ifndef TYPES_H
#define TYPES_H

#include <string>
using std::string;

typedef char* CharPtr;

enum Types {
    MISMATCH,
    NONE,
    INT_TYPE,
    REAL_TYPE,
    CHAR_TYPE
};

void checkAssignment(Types lValue, Types rValue, string message);
Types checkWhen(Types trueType, Types falseType);
Types checkSwitch(Types switchExprType, Types casesType, Types othersType);
Types checkCases(Types left, Types right);

Types checkArithmetic(Types left, Types right);
Types checkRemainder(Types left, Types right);
Types checkUnaryNumeric(Types operand);

Types checkRelational(Types left, Types right);

Types checkListElements(Types soFar, Types next);
void  checkListTypeMatch(Types declaredElem, Types literalElem);
void  checkSubscript(Types indexType);

Types checkIfBranches(Types a, Types b);
Types checkFold(Types listElemType);

void checkFunctionReturn(Types declaredReturn, Types bodyType);

#endif