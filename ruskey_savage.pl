%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%% Binární řetězce a hrany grafu %%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% generate_bitarray(+N, -X) :- generuje list X délky N, složený jen z 0 a 1
generate_bitarray(0, []).
generate_bitarray(N, [B|Rest]) :-
    N > 0,
    N1 is N - 1,
    (B = 0; B = 1),
    generate_bitarray(N1, Rest).

% vertices (+N, -Vertices):- vygeneruje vrcholy hyperkrychle v N dimenzích, vrcholy jsou reprezentovány jako list 0 a 1 
vertices(N, Vertices) :- 
    findall(X, generate_bitarray(N, X), Vertices).
 
% bit_difference(+X, +Y, -D) :- spočítá rozdíl (počet odlišných bitů) mezi dvěma binárními řetězci X a Y
bit_difference([], [], 0).
bit_difference([X|Xs], [Y|Ys], D) :-
    X = Y,
    bit_difference(Xs, Ys, D).

bit_difference([X|Xs], [Y|Ys], D) :-
    X \= Y,
    D1 is D - 1,
    bit_difference(Xs, Ys, D1).

% one_bit_difference(+X, +Y) :- platí, pokud se X a Y liší právě v jednom bitu
one_bit_difference(X, Y) :- bit_difference(X, Y, 1).

% edge(+V1, +V2) :- platí, pokud vrcholy V1 a V2 tvoří hranu hyperkrychle (liší se v jednom bitu)
edge(V1, V2) :- one_bit_difference(V1, V2).

% edges(+Vertices, -Edges) :- z množiny vrcholů vygeneruje všechny hrany hyperkrychle
edges(Vertices, Edges) :-
    findall((V1,V2), (
        select(V1, Vertices, Rest),
        member(V2, Rest),
        vertex_to_number(V1, N1),
        vertex_to_number(V2, N2),
        N1 < N2,
        edge(V1, V2)
    ), Edges).

% vertex_to_number(+Vertex, -N) :- převede binární reprezentaci vrcholu na celé číslo
vertex_to_number([], 0).
vertex_to_number([V | Vs], N):- V = 0, vertex_to_number(Vs, N1), N is 2 * N1.
vertex_to_number([V | Vs], N):- V = 1, vertex_to_number(Vs, N1), N is 2 * N1 + 1.

% vertices_to_number(+Vertices, -NumberedVertices) :- převede všechny vrcholy na číselnou reprezentaci
vertices_to_number(Vertices, NumberedVertices):- 
    maplist(vertex_to_number, Vertices, NumberedVertices).

% edge_to_number(+Edge, -NumberedEdge) :- převede hranu z binární na číselnou reprezentaci
edge_to_number((V1, V2), (N1, N2)) :-
    vertex_to_number(V1, N1),
    vertex_to_number(V2, N2).

% edges_to_number(+Edges, -NumberedEdges) :- převede všechny hrany na číselnou reprezentaci
edges_to_number(Edges, NumberedEdges) :-
    maplist(edge_to_number, Edges, NumberedEdges).


%%%%%%%%%%%%%%%%%%
%%%% Matching %%%%
%%%%%%%%%%%%%%%%%%

% disjoint_from_all(+Edge, +M) :- platí, pokud hrana Edge je disjunktní od všech hran v M
disjoint_from_all(_, []).

disjoint_from_all((A, B), [(C, D)|Rest]) :-
    \+ member(A, [C, D]),
    \+ member(B, [C, D]),
    disjoint_from_all((A, B), Rest).

% find_matching(+Edges, +Used, +Acc, -M) :- hledá párování přidáváním hran, které nesdílejí vrchol
find_matching([], _, M, M).

find_matching([(A,B)|Rest], Used, Acc, M) :-
    \+ member(A, Used), \+ member(B, Used),
    find_matching(Rest, [A,B|Used], [(A,B)|Acc], M).

find_matching([_|Rest], Used, Acc, M) :-
    find_matching(Rest, Used, Acc, M).

% is_matching_maximal(+Matching, +Edges) :- kontroluje, že párování Matching je maximální (nelze přidat další hranu)
is_matching_maximal(_, []).
is_matching_maximal(Matching, [Edge|Rest]):-
    \+ disjoint_from_all(Edge, Matching),
    is_matching_maximal(Matching, Rest).

% maximal_matching(+Edges, -M) :- najde jedno maximální párování hrany
maximal_matching(Edges, M):-
    find_matching(Edges, [], [], M),
    is_matching_maximal(M, Edges).

% maximal_matchings(+Edges, -Matchings) :- vygeneruje všechna maximální párování
maximal_matchings(Edges, Matchings) :-
    findall(M, maximal_matching(Edges, M), Matchings).


%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%% Hamiltonian Cycle Check %%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% edge_exists(+A, +B, +Edges) :- platí, pokud existuje hrana mezi A a B
edge_exists(A, B, Edges) :- 
    member((A, B), Edges);
    member((B, A), Edges).

% remove_edge(+A, +B, +Edges, -NewEdges) :- odstraní hranu (A,B) nebo (B,A) z množiny hran
remove_edge(A, B, Edges, NewEdges) :-
    select((A, B), Edges, NewEdges), 
    !;
    select((B, A), Edges, NewEdges).

% is_vertex_matched(+V, +Matching, -Next) :- vrací Next, pokud je vrchol V spárován hranou v Matching
is_vertex_matched(V, Matching, Next) :-
    member((V, Next), Matching);
    member((Next, V), Matching).


% has_hamilton_cycle(+Start, +Current, +Unvisited, +Edges, +MandatoryEdges, +PathSoFar, -FinalPath) :- 
% rekurzivně hledá Hamiltonovskou kružnici respektující povinné hrany z Matching
has_hamilton_cycle(Start, Start, [], _, _, FinalPath, FinalPath).

has_hamilton_cycle(Start, Current, Unvisited, Edges, MandatoryEdges, PathSoFar, FinalPath) :-
    is_vertex_matched(Current, MandatoryEdges, Next),
    \+ member(Next, PathSoFar),
    select(Next, Unvisited, NewUnvisited),
    remove_edge(Current, Next, Edges, NewEdges),
    remove_edge(Current, Next, MandatoryEdges, NewMandatoryEdges),
    has_hamilton_cycle(Start, Next, NewUnvisited, NewEdges, NewMandatoryEdges, [Next|PathSoFar], FinalPath).

has_hamilton_cycle(Start, Current, Unvisited, Edges, MandatoryEdges, PathSoFar, FinalPath) :-
    \+ is_vertex_matched(Current, MandatoryEdges, _),
    select(Next, Unvisited, NewUnvisited),
    \+ member(Next, PathSoFar),
    edge_exists(Current, Next, Edges),
    remove_edge(Current, Next, Edges, NewEdges),
    has_hamilton_cycle(Start, Next, NewUnvisited, NewEdges, MandatoryEdges, [Next|PathSoFar], FinalPath).


% hamiltonian_cycle(+Vertices, +Edges, +Matchings, -Cycles) :- pro každé párování zkusí nalézt Hamiltonovskou kružnici
hamiltonian_cycle(_, _, [], []).

hamiltonian_cycle(Vertices, Edges, [Matching|Matchings], [Cycle|Cycles]) :-
    Vertices = [Start|_],
    has_hamilton_cycle(Start, Start, Vertices, Edges, Matching, [], Cycle),
    hamiltonian_cycle(Vertices, Edges, Matchings, Cycles),
    !.

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%% Main predicate and printing %%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% ruskey_savage(+N) :- ověří Ruskey-Savage hypotézu pro N-rozměrnou hyperkrychli a vypíše výsledky
ruskey_savage(N):-
    vertices(N, Vertices), 
    vertices_to_number(Vertices, NumberedVertices), 
    edges(Vertices, Edges), 
    edges_to_number(Edges, NumberedEdges), 
    maximal_matchings(NumberedEdges, Matchings),
    (hamiltonian_cycle(NumberedVertices, NumberedEdges, Matchings, Cycles) ->
        write('Ruskey-Savage hypothesis HOLDS for number of vertices: '), writeln(N),
        print_results(NumberedEdges, Matchings, Cycles)
    ;
        writeln('Ruskey-Savage hypothesis is NOT TRUE')
    ).

% print_results(+Edges, +Matchings, +Cycles) :- vytiskne hrany, maximální párování a nalezené Hamiltonovské kružnice
print_results(NumberedEdges, Matchings, Cycles):-
    writeln('Edges:'),
    print_edges(NumberedEdges),
    writeln('Maximal matchings and corresponding Hamiltonian cycles:'),
    print_matchings_and_cycles(Matchings, Cycles).

% print_edges(+Edges) :- vytiskne všechny hrany
print_edges([]):- writeln('-----------------------------').
print_edges([Edge|Edges]):-
    write(' - '), writeln(Edge),
    print_edges(Edges).

% print_matchings_and_cycles(+Matchings, +Cycles) :- vytiskne všechna párování a k nim příslušné cykly   
print_matchings_and_cycles([], []):- writeln('-----------------------------').
print_matchings_and_cycles([Matching|Matchings], [Cycle|Cycles]):-
    writeln(Matching),
    write(' -> '), writeln(Cycle),
    print_matchings_and_cycles(Matchings, Cycles).