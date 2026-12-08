%% Testes sem interface: mesmo ciclo do gmap.py (decide -> executa -> atualiza_obs, verifica_player)
%% Uso: swipl -g testes -t halt testes.pl
:- consult(main).

carrega_mapa(F) :- retractall(tile(_,_,_)), setup_call_cleanup(open(F, read, S), le_tiles(S), close(S)).
le_tiles(S) :- read(S, T), ( T == end_of_file -> true ; (T = tile(_,_,_) -> assertz(T) ; true), le_tiles(S) ).

partida(Mapa, Pontos, Ouro, Vivo, Acoes) :-
    carrega_mapa(Mapa), reset_game, reset_agente, atualiza_obs, verifica_player,
    ciclo(0, Acoes),
    pontuacao(Pontos), ouros(Ouro),
    ( posicao(_, _, morto) -> Vivo = 0 ; Vivo = 1 ).

ciclo(N, N) :- posicao(_, _, morto), !.
ciclo(N0, N) :- N0 < 2000, executa_acao(A), !, ignore(A), atualiza_obs, verifica_player,
                N1 is N0 + 1, ciclo(N1, N).
ciclo(N, N).

% Cada mapa N vezes (teletransporte e dano sao aleatorios) => sementes fixas para resultado reproduzivel
testes :- testes(100).
testes(N) :-
    format("| Mapa | Pontuacao media (min/max) | Ouro medio | Sobrevivencia | Acoes medias |~n|---|---|---|---|---|~n"),
    forall(member(M, ['mapa_facil.pl', 'mapa_medio.pl', 'mapa_dificil.pl']),
           ( findall(r(P, O, V, A), (between(1, N, S), set_random(seed(S)), partida(M, P, O, V, A)), Rs),
             findall(P, member(r(P,_,_,_), Rs), Ps), findall(O, member(r(_,O,_,_), Rs), Os),
             findall(V, member(r(_,_,V,_), Rs), Vs), findall(A, member(r(_,_,_,A), Rs), As),
             media(Ps, MP), min_list(Ps, Min), max_list(Ps, Max), media(Os, MO), media(Vs, MV), media(As, MA),
             SV is MV * 100,
             format("| ~w | ~1f (~w/~w) | ~2f | ~0f% | ~1f |~n", [M, MP, Min, Max, MO, SV, MA]) )).

media(L, M) :- sum_list(L, S), length(L, N), M is S / N.
