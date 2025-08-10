(* Simple example demonstrating the concise ubench API *)

open Ubench

let () =
  (* The new API automatically ignores return values, no need for explicit ignore *)
  let benchmarks =
    [
      bench "addition" (fun () -> 1 + 1);
      bench "string_concat" (fun () -> "hello" ^ " world");
      bench "list_length" (fun () -> List.length [ 1; 2; 3; 4; 5 ]);
      bench "array_make" (fun () -> Array.make 100 0);
    ]
  in

  (* Run with default configuration *)
  let _ = run benchmarks in
  ()
