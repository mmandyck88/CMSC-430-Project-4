// CMSC 430 Compiler Theory and Design
// Melissa Mandyck
// Project 4 
// UMGC CITE
// Spring 2026

// This file contains the bodies of the type checking functions

#include <string>
#include <vector>

using namespace std;

#include "types.h"
#include "listing.h"

static inline bool isNumeric(Types t) {
    return t == INT_TYPE || t == REAL_TYPE;
}
void checkAssignment(Types lValue, Types rValue, string message) {
    if (lValue == MISMATCH || rValue == MISMATCH)
        return;

    if (lValue == INT_TYPE && rValue == REAL_TYPE) {
        if (message == "Variable Initialization")
            appendError(GENERAL_SEMANTIC, "Illegal Narrowing Variable Initialization");
        else if (message == "Function Return")
            appendError(GENERAL_SEMANTIC, "Illegal Narrowing Function Return");
        else
            appendError(GENERAL_SEMANTIC, "Illegal Narrowing " + message);
        return;
    }

    if (lValue == REAL_TYPE && rValue == INT_TYPE)
        return;

    if (lValue != rValue)
        appendError(GENERAL_SEMANTIC, "Type Mismatch on " + message);
}

Types checkWhen(Types trueType, Types falseType) {
    if (trueType == MISMATCH || falseType == MISMATCH)
        return MISMATCH;

    if (trueType != falseType) {
        appendError(GENERAL_SEMANTIC, "When Types Mismatch");
        return MISMATCH;
    }
    return trueType;
}

Types checkSwitch(Types switchExprType, Types casesType, Types othersType) {
    if (switchExprType != MISMATCH && switchExprType != INT_TYPE)
        appendError(GENERAL_SEMANTIC, "Switch Expression Not Integer");

    return checkCases(casesType, othersType);
}

Types checkCases(Types left, Types right) {
    if (left == NONE)
        return right;

    if (left == right)
        return right;

    appendError(GENERAL_SEMANTIC, "Case Types Mismatch");
    return MISMATCH;
}


Types checkArithmetic(Types left, Types right) {
    if (left == MISMATCH || right == MISMATCH)
        return MISMATCH;

    if (!isNumeric(left) || !isNumeric(right)) {
        appendError(GENERAL_SEMANTIC, "Arithmetic Operator Requires Numeric Types");
        return MISMATCH;
    }

    if (left == REAL_TYPE || right == REAL_TYPE)
        return REAL_TYPE;

    return INT_TYPE;
}


Types checkUnaryNumeric(Types operand) {
    if (operand == MISMATCH)
        return MISMATCH;

    if (!isNumeric(operand)) {
        appendError(GENERAL_SEMANTIC, "Arithmetic Operator Requires Numeric Types");
        return MISMATCH;
    }
    return operand;
}


Types checkRemainder(Types left, Types right) {
    if (left == MISMATCH || right == MISMATCH)
        return MISMATCH;

    if (left != INT_TYPE || right != INT_TYPE) {
        appendError(GENERAL_SEMANTIC, "Remainder Operator Requires Integer Operands");
        return MISMATCH;
    }
    return INT_TYPE;
}

Types checkRelational(Types left, Types right) {
    if (left == MISMATCH || right == MISMATCH)
        return MISMATCH;

    bool leftChar = (left == CHAR_TYPE);
    bool rightChar = (right == CHAR_TYPE);

    if (leftChar != rightChar) {
        appendError(GENERAL_SEMANTIC,
            "Character Literals Cannot be Compared to Numeric Expressions");
        return MISMATCH;
    }

    return INT_TYPE; // boolean-like result
}


Types checkListElements(Types soFar, Types next) {
    if (soFar == MISMATCH || next == MISMATCH)
        return MISMATCH;

    if (soFar != next) {
        appendError(GENERAL_SEMANTIC, "List Element Types Do Not Match");
        return MISMATCH;
    }
    return soFar;
}


void checkListTypeMatch(Types declaredElem, Types literalElem) {
    if (declaredElem == MISMATCH || literalElem == MISMATCH)
        return;

    if (declaredElem != literalElem)
        appendError(GENERAL_SEMANTIC, "List Type Does Not Match Element Types");
}


void checkSubscript(Types indexType) {
    if (indexType == MISMATCH)
        return;

    if (indexType != INT_TYPE)
        appendError(GENERAL_SEMANTIC, "List Subscript Must Be Integer");
}


Types checkIfBranches(Types a, Types b) {
    if (a == MISMATCH || b == MISMATCH)
        return MISMATCH;

    if (a != b) {
        appendError(GENERAL_SEMANTIC, "If-Elsif-Else Type Mismatch");
        return MISMATCH;
    }
    return a;
}


Types checkFold(Types listElemType) {
    if (listElemType == MISMATCH)
        return MISMATCH;

    if (!isNumeric(listElemType)) {
        appendError(GENERAL_SEMANTIC, "Fold Requires A Numeric List");
        return MISMATCH;
    }
    return listElemType;
}


void checkFunctionReturn(Types declaredReturn, Types bodyType) {
    if (declaredReturn == MISMATCH || bodyType == MISMATCH)
        return;

    if (declaredReturn == INT_TYPE && bodyType == REAL_TYPE) {
        appendError(GENERAL_SEMANTIC, "Illegal Narrowing Function Return");
        return;
    }

    if (declaredReturn == REAL_TYPE && bodyType == INT_TYPE)
        return; // widening allowed

    if (declaredReturn != bodyType)
        appendError(GENERAL_SEMANTIC, "Type Mismatch on Function Return");
}