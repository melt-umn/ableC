grammar edu:umn:cs:melt:ableC:abstractsyntax:host;

abstract production typesCompatibleExpr
top::Expr ::= l::TypeName  r::TypeName
{
  propagate env, envScope, host, errors, globalDecls, functionDecls, defs, freeVariables, controlStmtContext;
  top.pp = ppConcat([text("__builtin_types_compatible_p("), l.pp, text(", "), r.pp, text(")")]);
  top.typerep = builtinType(nilQualifier(), signedType(intType()));
  top.isLValue = false;

  top.defsSG := []; -- ?
  top.bindDefsSG := [];
  top.globalDefsSG := l.globalDefsSG ++ r.globalDefsSG;
  top.functionScopeDefsSG := l.functionScopeDefsSG ++ r.functionScopeDefsSG;
}
abstract production vaArgExpr
top::Expr ::= e::Expr  ty::TypeName
{
  propagate env, envScope, host, errors, globalDecls, functionDecls, defs, freeVariables,controlStmtContext;
  top.pp = ppConcat([text("__builtin_va_arg("), e.pp, text(", "), ty.pp, text(")")]);
  top.typerep = ty.typerep;
  top.isLValue = false;

  top.defsSG := []; -- ?
  top.bindDefsSG := [];
  top.globalDefsSG := e.globalDefsSG ++ ty.globalDefsSG;
  top.functionScopeDefsSG := e.functionScopeDefsSG ++ ty.functionScopeDefsSG;
}

abstract production offsetofExpr
top::Expr ::= ty::TypeName  e::MemberDesignator
{
  propagate env, envScope, host, errors, globalDecls, functionDecls, defs, freeVariables, controlStmtContext;
  top.pp = ppConcat([text("__builtin_offsetof("), ty.pp, text(", "), e.pp, text(")")]);
  top.typerep = builtinType(nilQualifier(), signedType(intType()));
  top.isLValue = false;
  top.isSimple = true;

  top.defsSG := []; -- ?
  top.bindDefsSG := [];
  top.globalDefsSG := ty.globalDefsSG ++ e.globalDefsSG;
  top.functionScopeDefsSG := ty.functionScopeDefsSG ++ e.functionScopeDefsSG;
}

tracked nonterminal MemberDesignator with pp, host, errors, globalDecls, functionDecls,
  defs, env, envScope, freeVariables, controlStmtContext,
  globalDefsSG, functionScopeDefsSG;
flowtype MemberDesignator = decorate {env, envScope, controlStmtContext};

propagate env, envScope, host, errors, globalDecls, functionDecls, defs, freeVariables, controlStmtContext on MemberDesignator;

abstract production initialMemberDesignator
top::MemberDesignator ::= id::Name
{
  top.pp = id.pp;

  top.globalDefsSG := [];
  top.functionScopeDefsSG := [];
}
abstract production fieldMemberDesignator
top::MemberDesignator ::= d::MemberDesignator  id::Name
{
  top.pp = ppConcat([d.pp, text("."), id.pp]);

  top.globalDefsSG := d.globalDefsSG;
  top.functionScopeDefsSG := d.functionScopeDefsSG;
}
abstract production derefMemberDesignator
top::MemberDesignator ::= d::MemberDesignator  id::Name
{
  top.pp = ppConcat([d.pp, text("->"), id.pp]);

  top.globalDefsSG := d.globalDefsSG;
  top.functionScopeDefsSG := d.functionScopeDefsSG;
}
abstract production arrayMemberDesignator
top::MemberDesignator ::= d::MemberDesignator  e::Expr
{
  top.pp = ppConcat([d.pp, text("["), e.pp, text("]")]);

  top.globalDefsSG := d.globalDefsSG ++ d.functionScopeDefsSG;
  top.functionScopeDefsSG := d.functionScopeDefsSG ++ e.functionScopeDefsSG;
}

abstract production isConstantExpr
top::Expr ::= e::Expr
{
  propagate env, envScope, host, errors, globalDecls, functionDecls, defs, freeVariables, controlStmtContext;
  top.pp = ppConcat([text("__builtin_constant_p("), e.pp, text(")")]);
  top.typerep = builtinType(nilQualifier(), signedType(intType()));
  top.isLValue = false;

  top.defsSG := []; -- ?
  top.bindDefsSG := [];
  top.globalDefsSG := e.globalDefsSG;
  top.functionScopeDefsSG := e.functionScopeDefsSG;
}

abstract production vaArgPackExpr
top::Expr ::=
{
  propagate env, envScope, host, errors, globalDecls, functionDecls, defs, freeVariables, controlStmtContext;
  top.pp = text("__builtin_va_arg_pack()");
  top.typerep = builtinType(nilQualifier(), voidType());
  top.isLValue = false;

  top.defsSG := [];
  top.bindDefsSG := [];
  top.globalDefsSG := [];
  top.functionScopeDefsSG := [];
}

abstract production expectExpr
top::Expr ::= eval::Expr  expected::Expr
{
  propagate env, envScope, host, errors, globalDecls, functionDecls, defs, freeVariables, controlStmtContext;
  top.pp = ppConcat([text("__builtin_expect("), eval.pp, text(", "), expected.pp, text(")")]);
  top.typerep = builtinType(nilQualifier(), signedType(intType()));
  top.isLValue = false;

  top.defsSG := []; -- ?
  top.bindDefsSG := [];
  top.globalDefsSG := eval.globalDefsSG ++ expected.globalDefsSG;
  top.functionScopeDefsSG := eval.functionScopeDefsSG ++ expected.functionScopeDefsSG;
}

abstract production vaStartExpr
top::Expr ::= lastParam::Name  valist::Name
{
  propagate env, envScope, host, errors, globalDecls, functionDecls, defs, freeVariables, controlStmtContext;
  top.pp = ppConcat([text("__builtin_va_start("), lastParam.pp, text(", "), valist.pp, text(")")]);
  top.typerep = builtinType(nilQualifier(), voidType());
  top.isLValue = false;

  top.defsSG := [];
  top.bindDefsSG := [];
  top.globalDefsSG := [];
  top.functionScopeDefsSG := [];
}
abstract production vaEndExpr
top::Expr ::= valist::Name
{
  propagate env, envScope, host, errors, globalDecls, functionDecls, defs, freeVariables, controlStmtContext;
  top.pp = ppConcat([text("__builtin_va_end("), valist.pp, text(")")]);
  top.typerep = builtinType(nilQualifier(), voidType());
  top.isLValue = false;

  top.defsSG := [];
  top.bindDefsSG := [];
  top.globalDefsSG := [];
  top.functionScopeDefsSG := [];
}

