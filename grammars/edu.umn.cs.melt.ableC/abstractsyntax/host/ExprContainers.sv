grammar edu:umn:cs:melt:ableC:abstractsyntax:host;

tracked nonterminal MaybeExpr with pp, host, isJust, errors, globalDecls, functionDecls,
  defs, env, envScope, maybeTyperep, freeVariables, justTheExpr, isLValue,
  integerConstantValue, controlStmtContext,
  defsSG, bindDefsSG, globalDefsSG, functionScopeDefsSG;

flowtype MaybeExpr = decorate {env, envScope, controlStmtContext},
  isJust {}, justTheExpr {}, maybeTyperep {decorate}, integerConstantValue {decorate};

synthesized attribute maybeTyperep :: Maybe<Type>;
synthesized attribute justTheExpr :: Maybe<Expr>;

propagate host, errors, globalDecls, functionDecls, defs, freeVariables, controlStmtContext on MaybeExpr;

abstract production justExpr
top::MaybeExpr ::= e::Expr
{
  propagate env, envScope;
  top.pp = e.pp;
  top.isJust = true;
  top.justTheExpr = just(^e);
  top.maybeTyperep = just(e.typerep);
  top.isLValue = e.isLValue;
  top.integerConstantValue = e.integerConstantValue;

  top.defsSG := e.defsSG;
  top.bindDefsSG := e.bindDefsSG;
  top.globalDefsSG := e.globalDefsSG;
  top.functionScopeDefsSG := e.functionScopeDefsSG;
}
abstract production nothingExpr
top::MaybeExpr ::=
{
  top.pp = notext();
  top.isJust = false;
  top.justTheExpr = nothing();
  top.maybeTyperep = nothing();
  top.isLValue = false;
  implicit top.integerConstantValue = ;

  top.defsSG := [];
  top.bindDefsSG := [];
  top.globalDefsSG := [];
  top.functionScopeDefsSG := [];
}

tracked nonterminal Exprs with pps, host, errors, globalDecls, functionDecls, defs, env, envScope,
  expectedTypes, argumentPosition, callExpr, argumentErrors, typereps, count, exprs,
  callVariadic, freeVariables, appendedExprs, appendedRes, isLValue, isSimple,
  bindName, bindRefExprs, bindDefs, hostBindDecls,
  controlStmtContext,
  defsSG, bindDefsSG, globalDefsSG, functionScopeDefsSG;

flowtype Exprs = decorate {env, envScope, controlStmtContext},
  argumentErrors {decorate, expectedTypes, argumentPosition, callExpr, callVariadic},
  count {}, appendedRes {appendedExprs};

{-- Initially 1. -}
inherited attribute argumentPosition :: Integer;
inherited attribute callExpr :: Decorated Expr;
inherited attribute callVariadic :: Boolean;
synthesized attribute argumentErrors :: [Message];

synthesized attribute count :: Integer;
synthesized attribute exprs :: [Expr];

inherited attribute appendedExprs :: Exprs;
synthesized attribute appendedRes :: Exprs;

synthesized attribute bindRefExprs :: [Expr];
synthesized attribute hostBindDecls :: Decls;

propagate host, errors, globalDecls, functionDecls, defs, controlStmtContext on Exprs;

abstract production consExpr
top::Exprs ::= h::Expr  t::Exprs
{
  propagate callExpr, callVariadic;

  top.pps = h.pp :: t.pps;
  top.freeVariables := h.freeVariables ++ removeDefsFromNames(h.defs, t.freeVariables);
  top.typereps = h.typerep :: t.typereps;
  top.count = 1 + t.count;
  top.exprs = ^h :: t.exprs;
  top.appendedRes = consExpr(^h, t.appendedRes);
  top.isLValue = t.isLValue;
  top.isSimple = h.isSimple && t.isSimple;

  top.argumentErrors =
   if null(top.expectedTypes) then
      if top.callVariadic then []
      else
        [errFromOrigin(top.callExpr, s"call expected ${toString(top.argumentPosition - 1)} arguments, got ${toString(top.argumentPosition + t.count)}")]
    else
     (if !typeAssignableTo(head(top.expectedTypes).defaultFunctionArrayLvalueConversion, h.typerep) then
        [errFromOrigin(h, s"argument ${toString(top.argumentPosition)} expected type ${show(80, head(top.expectedTypes))} (got ${show(80, h.typerep)})")] ++ t.argumentErrors
      else
        t.argumentErrors) ++
      case head(top.expectedTypes), h.typerep of
      | arrayType(_, _, staticArraySize(), constantArrayType(s1)), arrayType(_, _, _, constantArrayType(s2)) when s1 > s2 ->
        [wrnFromOrigin(h, s"array argument is too small; contains ${toString(s2)} elements, callee requires at least ${toString(s1)}")]
      | _, _ -> []
      end;
  t.expectedTypes = tail(top.expectedTypes);
  t.argumentPosition = top.argumentPosition + 1;
  t.appendedExprs = top.appendedExprs;

  h.env = top.env;
  t.env = addEnv(h.defs, h.env);

  h.envScope = top.envScope; -- ?
  t.envScope = top.envScope;

  h.bindName = name(top.bindName.name ++ "_" ++ toString(t.count));
  t.bindName = top.bindName;
  top.bindRefExprs = h.bindRefExpr :: t.bindRefExprs;
  top.bindDefs = h.bindDefs ++ t.bindDefs;
  top.hostBindDecls = consDecl(h.hostBindDecl, t.hostBindDecls);

  top.defsSG := []; -- ?
  top.bindDefsSG := [];
  top.globalDefsSG := h.globalDefsSG ++ t.globalDefsSG;
  top.functionScopeDefsSG := h.functionScopeDefsSG ++ t.functionScopeDefsSG;
}
abstract production nilExpr
top::Exprs ::=
{
  top.pps = [];
  top.freeVariables := [];
  top.typereps = [];
  top.count = 0;
  top.exprs = [];
  top.appendedRes = top.appendedExprs;
  top.isLValue = false;
  top.isSimple = true;
  top.bindRefExprs = [];
  top.bindDefs = [];
  top.hostBindDecls = nilDecl();

  top.argumentErrors =
    if null(top.expectedTypes) then []
    else
      [errFromOrigin(top.callExpr, s"call expected ${toString(top.argumentPosition + length(top.expectedTypes) - 1)} arguments, got only ${toString(top.argumentPosition - 1)}")];

  top.defsSG := [];
  top.bindDefsSG := [];
  top.globalDefsSG := [];
  top.functionScopeDefsSG := [];
}

function appendExprs
Exprs ::= e1::Exprs e2::Exprs
{
  propagate env, envScope;
  e1.appendedExprs = ^e2;
  return e1.appendedRes;
}

tracked nonterminal ExprOrTypeName with pp, host, hostDecls, errors, globalDecls, functionDecls,
  defs, env, envScope, typerep, freeVariables, isLValue, controlStmtContext,
  defsSG, bindDefsSG, globalDefsSG, functionScopeDefsSG;

flowtype ExprOrTypeName = decorate {env, envScope, controlStmtContext};

propagate env, envScope, host, hostDecls, errors, globalDecls, functionDecls, defs, freeVariables, controlStmtContext on ExprOrTypeName;

abstract production exprExpr
top::ExprOrTypeName ::= e::Expr
{
  top.pp = e.pp;
  -- Disregarding type exprs in e for hostDecls here.
  top.typerep = e.typerep;
  top.isLValue = e.isLValue;

  top.defsSG := [];
  top.bindDefsSG := [];
  top.globalDefsSG := e.globalDefsSG;
  top.functionScopeDefsSG := e.functionScopeDefsSG;
}
abstract production typeNameExpr
top::ExprOrTypeName ::= ty::TypeName
{
  top.pp = ty.pp;
  top.typerep = ty.typerep;
  top.isLValue = false;

  top.defsSG := [];
  top.bindDefsSG := [];
  top.globalDefsSG := ty.globalDefsSG;
  top.functionScopeDefsSG := ty.functionScopeDefsSG;
}


