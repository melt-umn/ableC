grammar edu:umn:cs:melt:ableC:abstractsyntax:env;

-- SG attrs

inherited attribute lexEdge::Maybe<Decorated SGNode> occurs on SGNode;
inherited attribute seqEdge::Maybe<Decorated SGNode> occurs on SGNode;
inherited attribute funcEdge::Maybe<Decorated SGNode> occurs on SGNode;
inherited attribute globEdge::Maybe<Decorated SGNode> occurs on SGNode;

inherited attribute tagsSG::Contribs<TagItem> occurs on SGNode;
inherited attribute valsSG::Contribs<ValueItem> occurs on SGNode;
inherited attribute miscsSG::Contribs<MiscItem> occurs on SGNode;
inherited attribute refIdsSG::Contribs<RefIdItem> occurs on SGNode;
inherited attribute defersSG::Contribs<Decl> occurs on SGNode;

-- don't propagate these for now
monoid attribute globalDefsSG::[Def];
monoid attribute functionScopeDefsSG::[Def];
monoid attribute defsSG::[Def];
monoid attribute bindDefsSG::[Def];

-- mimics `env` attribute, but passing down 1 scope graph node instead of a list
-- of different scoping structures for each namespace
-- currently won't be demanded
inherited attribute envScope::Decorated SGNode;

-- Scope prods

nonterminal SGNode;

production mkScope
top::SGNode ::= 
{}

-- Query using Brzozowski dirivatives

{-
type Predicate = (Boolean ::= Datum);

fun resolve
[Decorated SGNode] ::= p::Predicate r::Regex s::Decorated SGNode
=
  let cont::[Decorated SGNode] =
    let validLabels::[Label] = r.first in
      foldl(
        \acc::(Maybe<Label>, [Decorated SGNode]) nextLab::Label ->
          let prevLab::Maybe<Label> = acc.1 in
            let prevRes::[Decorated SGNode] = acc.2 in
              let nextRes::[Decorated SGNode] = concat(map(resolve(p, r.deriv(nextLab), _),
                                                          nextLab.demand(s))) in
                (just(nextLab), prevRes ++ nextRes)
              end
            end
          end,
        (nothing(), []),
        validLabels
      ).2
    end
  in
    case r.simplify of
    | regexEmpty() -> []
    | _ -> if p(s.datum) && r.nullable then s::cont else cont
    end
  end;
-}

fun resolveValueSG [ValueItem] ::= name::String s::Decorated SGNode =
  let here::Contribs<ValueItem> = filter(\p::(String, ValueItem) -> p.1 == name, s.valsSG) in
    if !null(here) then map(snd, here)
    else if s.lexEdge.isJust then resolveValueSG(name, s.lexEdge.fromJust)
    else if s.seqEdge.isJust then resolveValueSG(name, s.seqEdge.fromJust)
    else []
  end;

fun resolveTagSG [TagItem] ::= name::String s::Decorated SGNode =
  let here::Contribs<TagItem> = filter(\p::(String, TagItem) -> p.1 == name, s.tagsSG) in
    if !null(here) then map(snd, here)
    else if s.lexEdge.isJust then resolveTagSG(name, s.lexEdge.fromJust)
    else if s.seqEdge.isJust then resolveTagSG(name, s.seqEdge.fromJust)
    else []
  end;

fun resolveRefIdSG [RefIdItem] ::= name::String s::Decorated SGNode =
  let here::Contribs<RefIdItem> = filter(\p::(String, RefIdItem) -> p.1 == name, s.refIdsSG) in
    if !null(here) then map(snd, here)
    else if s.lexEdge.isJust then resolveRefIdSG(name, s.lexEdge.fromJust)
    else if s.seqEdge.isJust then resolveRefIdSG(name, s.seqEdge.fromJust)
    else []
  end;

fun resolveDeferredDeclsSG [Decl] ::= name::String s::Decorated SGNode =
  let here::Contribs<Decl> = filter(\p::(String, Decl) -> p.1 == name, s.defersSG) in
    if !null(here) then map(snd, here)
    else if s.lexEdge.isJust then resolveDeferredDeclsSG(name, s.lexEdge.fromJust)
    else if s.seqEdge.isJust then resolveDeferredDeclsSG(name, s.seqEdge.fromJust)
    else []
  end;

fun resolveMiscSG [MiscItem] ::= name::String s::Decorated SGNode =
  let here::Contribs<MiscItem> = filter(\p::(String, MiscItem) -> p.1 == name, s.miscsSG) in
    if !null(here) then map(snd, here)
    else if s.lexEdge.isJust then resolveMiscSG(name, s.lexEdge.fromJust)
    else if s.seqEdge.isJust then resolveMiscSG(name, s.seqEdge.fromJust)
    else []
  end;

fun resolveValueInLocalScopeSG [ValueItem] ::= name::String s::Decorated SGNode =
  --map(snd, filter(\p::(String, ValueItem) -> p.1 == name, s.valsSG));
  let here::Contribs<ValueItem> = filter(\p::(String, ValueItem) -> p.1 == name, s.valsSG) in
    if !null(here) then map(snd, here)
    else if s.seqEdge.isJust then resolveValueInLocalScopeSG(name, s.seqEdge.fromJust)
    else []
  end;

fun resolveTagInLocalScopeSG [TagItem] ::= name::String s::Decorated SGNode =
  --map(snd, filter(\p::(String, TagItem) -> p.1 == name, s.tagsSG));
  let here::Contribs<TagItem> = filter(\p::(String, TagItem) -> p.1 == name, s.tagsSG) in
    if !null(here) then map(snd, here)
    else if s.seqEdge.isJust then resolveTagInLocalScopeSG(name, s.seqEdge.fromJust)
    else []
  end;

fun resolveMiscInLocalScopeSG [MiscItem] ::= name::String s::Decorated SGNode =
  --map(snd, filter(\p::(String, MiscItem) -> p.1 == name, s.miscsSG));
  let here::Contribs<MiscItem> = filter(\p::(String, MiscItem) -> p.1 == name, s.miscsSG) in
    if !null(here) then map(snd, here)
    else if s.seqEdge.isJust then resolveMiscInLocalScopeSG(name, s.seqEdge.fromJust)
    else []
  end;

-- Helpful declarations

fun placeholderScope Decorated SGNode ::= =
  decorate mkScope() with {
    lexEdge = nothing();
    seqEdge = nothing();
    funcEdge = nothing(); globEdge = nothing();
    tagsSG = []; valsSG = []; miscsSG = []; refIdsSG = []; defersSG = [];
  };

type AllContribs = (Contribs<TagItem>, Contribs<ValueItem>, Contribs<RefIdItem>,
                    Contribs<Decl>, Contribs<MiscItem>);

fun partDefs AllContribs ::= ds::[Def] =
  partDefsInternal(ds, ([], [], [], [], []))
;

fun partDefsInternal AllContribs ::= ds::[Def] acc::AllContribs =
  case ds of
  | []    -> acc
  | d::ds ->
      let accum::(AllContribs, [Def]) = 
        case d of
        | tagDef(s, l) ->
            (((s, l)::acc.1, acc.2, acc.3, acc.4, acc.5), [])
        | valueDef(s, l) ->
            ((acc.1, (s, l)::acc.2, acc.3, acc.4, acc.5), [])
        | refIdDef(s, l) ->
            ((acc.1, acc.2, (s, l)::acc.3, acc.4, acc.5), [])
        | deferredDeclDef(s, l) ->
            ((acc.1, acc.2, acc.3, (s, ^l)::acc.4, acc.5), [])
        | miscDef(s, l) ->
            ((acc.1, acc.2, acc.3, acc.4, (s, l)::acc.5), [])
        --| globalDefsDef(ds) ->
        --    (acc, ds)
        | _ -> (acc, [])
        end
      in
        partDefsInternal(accum.2 ++ ds, accum.1)
      end
  end
;

fun newScopeLex Decorated SGNode ::= lex::Decorated SGNode ds::[Def] =
   newScopeBoth(just(lex), nothing(), ds);
  
fun newScopeSeq Decorated SGNode ::= seq::Decorated SGNode ds::[Def] =
   newScopeBoth(nothing(), just(seq), ds);

fun newScopeGlob Decorated SGNode ::= ds::[Def] =
  newScopeBoth(nothing(), nothing(), ds);


fun newScopeBoth Decorated SGNode ::= lex::Maybe<Decorated SGNode> seq::Maybe<Decorated SGNode> ds::[Def] =
  let splitDefs::AllContribs = partDefs(ds)
  in
    decorate mkScope() with {
      lexEdge = lex;
      seqEdge = seq;
      funcEdge = nothing(); globEdge = nothing(); -- todo
      tagsSG = splitDefs.1;
      valsSG = splitDefs.2;
      refIdsSG = splitDefs.3;
      defersSG = splitDefs.4;
      miscsSG = splitDefs.5;
    }
  end
;

fun newScopeEmpty Decorated SGNode ::= =
  decorate mkScope() with {
    lexEdge = nothing();
    seqEdge = nothing();
    funcEdge = nothing(); globEdge = nothing();
    tagsSG = [];
    valsSG = [];
    refIdsSG = [];
    defersSG = [];
    miscsSG = [];
  }
;