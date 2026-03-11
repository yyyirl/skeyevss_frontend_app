enum XOperator {
  eq('='),
  lt('<'),
  lte('<='),
  gt('>'),
  gte('>='),
  neq('!='),
  in_('IN'),
  jin('jin'),
  notin('notin'),
  jai('ai'),
  jac('aic'),
  jal('ail'),
  like('like'),
  match_('match'),
  matchPhrase('match_phrase'),
  fulltextBoolMatch('fbm');

  const XOperator(this.value);

  final String value;

  String toReqString() => value;
}

enum XOperatorOuter {
  and('and'),
  or('or');

  const XOperatorOuter(this.value);

  final String value;

  String toReqString() => value;
}
