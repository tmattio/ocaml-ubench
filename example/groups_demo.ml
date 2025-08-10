(* Example demonstrating ubench's group/hierarchy features with the new concise API *)

open Ubench

let () =
  let benchmarks =
    [
      (* Single benchmarks - no need for ignore thanks to polymorphic type *)
      bench "simple_addition" (fun () -> 1 + 1);
      bench "string_concat" (fun () -> "hello" ^ " " ^ "world");
      (* Group of string operations *)
      group "strings"
        [
          bench "concat_2" (fun () -> "a" ^ "b");
          bench "concat_5" (fun () ->
              String.concat "" [ "a"; "b"; "c"; "d"; "e" ]);
          bench "length_short" (fun () -> String.length "hello");
          bench "length_long" (fun () -> String.length (String.make 1000 'x'));
          bench "uppercase" (fun () -> String.uppercase_ascii "hello world");
          bench "lowercase" (fun () -> String.lowercase_ascii "HELLO WORLD");
        ];
      (* Group of list operations with nested groups *)
      group "lists"
        [
          (* Basic operations *)
          group "basic"
            [
              bench "map" (fun () ->
                  List.map (fun x -> x * 2) [ 1; 2; 3; 4; 5 ]);
              bench "filter" (fun () ->
                  List.filter (fun x -> x mod 2 = 0) [ 1; 2; 3; 4; 5 ]);
              bench "fold_left" (fun () ->
                  List.fold_left ( + ) 0 [ 1; 2; 3; 4; 5 ]);
              bench "rev" (fun () -> List.rev [ 1; 2; 3; 4; 5 ]);
            ];
          (* Operations on different sizes *)
          group "by_size"
            [
              bench "length_10" (fun () -> List.length (List.init 10 Fun.id));
              bench "length_100" (fun () -> List.length (List.init 100 Fun.id));
              bench "length_1000" (fun () ->
                  List.length (List.init 1000 Fun.id));
              bench "sum_10" (fun () ->
                  List.fold_left ( + ) 0 (List.init 10 Fun.id));
              bench "sum_100" (fun () ->
                  List.fold_left ( + ) 0 (List.init 100 Fun.id));
              bench "sum_1000" (fun () ->
                  List.fold_left ( + ) 0 (List.init 1000 Fun.id));
            ];
        ];
      (* Group using parameterized benchmarks *)
      group "arrays"
        (bench_param "init"
           ~params:[ ("10", 10); ("100", 100); ("1000", 1000) ]
           (fun ~param -> Array.init param (fun i -> i * i)));
      group "arrays"
        (bench_param "make"
           ~params:[ ("10", 10); ("100", 100); ("1000", 1000) ]
           (fun ~param -> Array.make param 0));
      (* Benchmark with setup/teardown *)
      group "hashtbl"
        [
          bench_with_setup "add_1000_elements"
            ~setup:(fun () -> Hashtbl.create 100)
            ~teardown:(fun _ -> ())
            ~f:(fun tbl ->
              for i = 0 to 999 do
                Hashtbl.add tbl i (string_of_int i)
              done);
          bench_with_setup "find_in_1000"
            ~setup:(fun () ->
              let tbl = Hashtbl.create 100 in
              for i = 0 to 999 do
                Hashtbl.add tbl i (string_of_int i)
              done;
              tbl)
            ~teardown:(fun _ -> ())
            ~f:(fun tbl ->
              for _ = 0 to 99 do
                ignore (Hashtbl.find_opt tbl (Random.int 1000))
              done);
        ];
      (* Math operations group *)
      group "math"
        [
          group "integer"
            [
              bench "add" (fun () -> 42 + 37);
              bench "mul" (fun () -> 42 * 37);
              bench "div" (fun () -> 42 / 37);
              bench "mod" (fun () -> 42 mod 37);
            ];
          group "float"
            [
              bench "add" (fun () -> 42.0 +. 37.0);
              bench "mul" (fun () -> 42.0 *. 37.0);
              bench "div" (fun () -> 42.0 /. 37.0);
              bench "sqrt" (fun () -> sqrt 42.0);
              bench "sin" (fun () -> sin 42.0);
              bench "cos" (fun () -> cos 42.0);
            ];
        ];
    ]
  in

  (* Run benchmarks - groups are automatically flattened with hierarchical names like:
     - simple_addition
     - strings/concat_2
     - lists/basic/map
     - lists/by_size/length_10
     - arrays/init[10]
     - math/integer/add
     - math/float/sqrt
  *)
  let results = run ~verbose:false benchmarks in

  (* Save results to files *)
  save_results_json "benchmark_results.json" results;
  save_results_csv "benchmark_results.csv" results;

  Printf.printf
    "\nResults saved to benchmark_results.json and benchmark_results.csv\n"
