grammar edu:umn:cs:melt:ableC:abstractsyntax:host;
--exports edu:umn:cs:melt:ableC:abstractsyntax:overload;

import edu:umn:cs:melt:ableC:abstractsyntax:builtins as builtinfunctions;

global fullErrorCheck::Boolean = true;

tracked nonterminal Root with pp, host, errors, env, defs, envScope, globalDefsSG, defsSG;
flowtype Root = decorate {env, envScope};

abstract production root
top::Root ::= d::GlobalDecls
{
  propagate host, defs, errors;
  
  top.pp = terminate(line(), d.pps);
  
  -- Root#2
  d.env = addEnv(builtinfunctions:getInitialEnvDefs(), top.env);
  
  -- d.envScope = top.envScope;
  d.envScope = newScopeLex(top.envScope, builtinfunctions:getInitialEnvDefs()); -- stack overflow
  
  d.controlStmtContext = initialControlStmtContext;

  -- don't propagate for now
  top.globalDefsSG := d.globalDefsSG;
  top.defsSG := d.defsSG;
}

synthesized attribute srcAst::Root;
synthesized attribute hostAst::Root;
synthesized attribute srcPP::Document;
synthesized attribute hostPP::Document;
synthesized attribute finalPP::Document;
-- functions that given an error return false if the error should be dropped
synthesized attribute srcErrorFilters::[(Boolean ::= Message)] with ++;
synthesized attribute hostErrorFilters::[(Boolean ::= Message)] with ++;
tracked nonterminal Compilation with srcAst, hostAst, srcPP, hostPP, finalPP, 
  errors, env, defs, envScope, srcErrorFilters, hostErrorFilters,
  globalDefsSG, defsSG;
flowtype Compilation = decorate {env, envScope}, srcAst {}, hostAst {env, envScope}, srcPP {}, hostPP {env, envScope}, finalPP {env, envScope};

abstract production compilation
top::Compilation ::= srcAst::Root
{
  propagate defs;
  
  -- Root#1
  srcAst.env = top.env;
  srcAst.envScope = top.envScope;
  production hostAst::Root = srcAst.host;
  hostAst.env = top.env;
  hostAst.envScope = top.envScope;
  top.srcErrorFilters := [];
  top.hostErrorFilters := [];

  local srcErrors :: [Message] =
    foldr(\f::(Boolean ::= Message) e::[Message] -> filter(f, e), srcAst.errors, top.srcErrorFilters);

  local hostErrors :: [Message] =
    foldr(\f::(Boolean ::= Message) e::[Message] -> filter(f, e), hostAst.errors, top.hostErrorFilters);
  
  top.errors :=
    if !null(srcErrors)
    then srcErrors
    else if !fullErrorCheck
    then []
    else if !null(hostErrors)
    then [nested(loc("", -1, -1, -1, -1, -1, -1), "Errors in host tree:", hostErrors)]
    else [];
  
  top.srcAst = ^srcAst;
  top.hostAst = ^hostAst;
  top.srcPP = srcAst.pp;
  top.hostPP = hostAst.pp;
  top.finalPP = top.hostPP;

  top.globalDefsSG := srcAst.globalDefsSG;
  top.defsSG := srcAst.defsSG;
}

{- There seem to be some efficiency issues with the way globalDecls are
   compupted and used.  We may want to do this computation a level higher
   (at the TranslationUnit level) and then not rely on forwarding, but
   instead computed the expanded tree as a synthesized attribute.

   I'm not sure this would help much, but something to ponder.

tracked nonterminal TranslationUnits with pp, errors;

abstract production consTranslationUnit
top::TranslationUnits ::= ts::TranslationUnit rest::TranslationUnits 
{
}

abstract production nilTranslationUnit
top::TranslationUnits ::= 
{
}

tracked nonterminal TranslationUnit with pp, errors;

abstract production translationUnit
top::TranslationUnit ::= d::Decl
{
}

-}
