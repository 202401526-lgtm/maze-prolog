:- initialization(main).

:- use_module(library(ansi_term)).

% ───────────── GAME STATE ─────────────
:- dynamic player_pos/2.
:- dynamic move_count/1.

% ───────────── MAZE ─────────────
maze([
 ['#','#','#','#','#','#','#','#','#','#'],
 ['#','s','.','.','.','#','.','.','.','#'],
 ['#','.','#','#','.','#','.','#','.','#'],
 ['#','.','#','.','.','.','.','#','.','#'],
 ['#','.','#','.','#','#','.','#','.','#'],
 ['#','.','.','.','.','#','.','.','.','#'],
 ['#','#','#','#','.','#','#','#','.','#'],
 ['#','.','.','#','.','.','.','#','.','#'],
 ['#','.','.','.','.','#','.','.','g','#'],
 ['#','#','#','#','#','#','#','#','#','#']
]).

% ───────────── START ─────────────
find_start(R,C) :-
    maze(M),
    nth0(R,M,Row),
    nth0(C,Row,'s').

walkable(X) :- X \= '#'.

% ───────────── INIT ─────────────
init :-
    retractall(player_pos(_,_)),
    retractall(move_count(_)),
    find_start(R,C),
    assert(player_pos(R,C)),
    assert(move_count(0)).

% ───────────── MOVEMENT ─────────────
move(up, -1, 0).
move(down, 1, 0).
move(left, 0, -1).
move(right, 0, 1).

try_move(Dir) :-
    player_pos(R,C),
    move(Dir,DR,DC),
    NR is R+DR,
    NC is C+DC,
    maze(M),
    nth0(NR,M,Row),
    nth0(NC,Row,Cell),
    walkable(Cell),
    retract(player_pos(R,C)),
    assert(player_pos(NR,NC)),
    move_count(N),
    retract(move_count(N)),
    N1 is N+1,
    assert(move_count(N1)),
    !.

try_move(_).

% ───────────── RENDER ─────────────
render :-
    nl,
    maze(M),
    player_pos(PR,PC),
    forall(
        nth0(R,M,Row),
        (
            forall(
                nth0(C,Row,Cell),
                (
                    (R=:=PR, C=:=PC ->
                        ansi_format([fg(green),bold],'P ',[])
                    ;
                        render_cell(Cell)
                    )
                )
            ),
            nl
        )
    ),
    move_count(N),
    format('Moves: ~w~n',[N]).

render_cell('#') :- ansi_format([fg(red)],'# ',[]).
render_cell('.') :- write('. ').
render_cell('s') :- write('. ').
render_cell('g') :- ansi_format([fg(yellow),bold],'G ',[]).

% ───────────── GAME LOOP ─────────────
loop :-
    render,
    read(Input),
    ( Input = quit ->
        write('Bye!'), nl, halt
    ;
        try_move(Input),
        ( at_goal ->
            render,
            write('YOU WIN!'), nl, halt
        ;
            loop
        )
    ).

at_goal :-
    player_pos(R,C),
    maze(M),
    nth0(R,M,Row),
    nth0(C,Row,'g').

% ───────────── MAIN ─────────────
main :-
    init,
    write('Maze Game Started!'), nl,
    write('Commands: up. down. left. right. quit.'), nl,
    loop.