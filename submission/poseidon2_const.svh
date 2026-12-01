// Generated from the Rust reference. Do not edit.
function automatic logic [63:0] internal_rc(input integer i);
  case (i)
    0: internal_rc = 64'h97f7798a784ad863;
    1: internal_rc = 64'hd1d2bf082f60d4f0;
    2: internal_rc = 64'h69a377a79f9ad206;
    3: internal_rc = 64'ha9d06906a3858e24;
    4: internal_rc = 64'h295275001eede5b5;
    5: internal_rc = 64'h5874e441117bd746;
    6: internal_rc = 64'h8a084bbba8ed86cc;
    7: internal_rc = 64'h3defd7645cde6425;
    8: internal_rc = 64'h3998cfe6871cc137;
    9: internal_rc = 64'h3e52ef8bca48314a;
    10: internal_rc = 64'h964a209f85dc9ecc;
    11: internal_rc = 64'h3fcc9ee82cc4577e;
    12: internal_rc = 64'h8e79b4a5d0096d6d;
    13: internal_rc = 64'h8492362ad2392556;
    14: internal_rc = 64'hee72f470262574d6;
    15: internal_rc = 64'h1e0e18496da2444a;
    16: internal_rc = 64'h0f3a74bf215eaac6;
    17: internal_rc = 64'h1b061b76a1c0ded3;
    18: internal_rc = 64'h192c42d86803d7a6;
    19: internal_rc = 64'hf6d49ff997ae0260;
    20: internal_rc = 64'h3ec372e7a0fa3786;
    21: internal_rc = 64'h5538cdf4f23445d3;
    default: begin $error("constant index"); internal_rc = 64'h0; end
  endcase
endfunction
function automatic logic [63:0] matrix_diag(input integer i);
  case (i)
    0: matrix_diag = 64'hc3b6c08e23ba9300;
    1: matrix_diag = 64'hd84b5de94a324fb6;
    2: matrix_diag = 64'h0d0c371c5b35b84f;
    3: matrix_diag = 64'h7964f570e7188037;
    4: matrix_diag = 64'h5daf18bbd996604b;
    5: matrix_diag = 64'h6743bc47b9595257;
    6: matrix_diag = 64'h5528b9362c59bb70;
    7: matrix_diag = 64'hac45e25b7127b68b;
    8: matrix_diag = 64'ha2077d7dfbb606b5;
    9: matrix_diag = 64'hf3faac6faee378ae;
    10: matrix_diag = 64'h0c6388b51545e883;
    11: matrix_diag = 64'hd27dbb6944917b60;
    default: begin $error("constant index"); matrix_diag = 64'h0; end
  endcase
endfunction
function automatic logic [63:0] initial_rc(input integer round, input integer i);
  case (round * 12 + i)
    0: initial_rc = 64'hc002e770975b1607;
    1: initial_rc = 64'hbca51a8dfe14593a;
    2: initial_rc = 64'h72938dfbe774f7f9;
    3: initial_rc = 64'he4f2fe29e03234ac;
    4: initial_rc = 64'hd5e0ba2f541b6449;
    5: initial_rc = 64'hec33b868f3cc46c1;
    6: initial_rc = 64'h486dcb55419d475a;
    7: initial_rc = 64'h6c1cb2a358cc24f1;
    8: initial_rc = 64'he3f30d509a1436bb;
    9: initial_rc = 64'hd9a64f068dca7c29;
    10: initial_rc = 64'he59b3f57aabba1ae;
    11: initial_rc = 64'h2a3dd4505b478fdc;
    12: initial_rc = 64'hada1f8dc7676ed25;
    13: initial_rc = 64'h2711aa8b5509d516;
    14: initial_rc = 64'h4ae6acd0c9c92897;
    15: initial_rc = 64'h56eb3d6b5256d67a;
    16: initial_rc = 64'h1f7a9d55923bf51e;
    17: initial_rc = 64'h3600427d397a7f68;
    18: initial_rc = 64'he5076df75b72c3d0;
    19: initial_rc = 64'hfcd59aa12c6090ad;
    20: initial_rc = 64'hcd895e8c68b57a9e;
    21: initial_rc = 64'h41df7ef9d730ae3e;
    22: initial_rc = 64'hee3e2b889abe977d;
    23: initial_rc = 64'hd29bb7edbeb9c405;
    24: initial_rc = 64'h7d5c08eef608e382;
    25: initial_rc = 64'h89ae889caaf0802c;
    26: initial_rc = 64'hb35a8e976d2af617;
    27: initial_rc = 64'hdb14234eafaf5173;
    28: initial_rc = 64'h78f04462d48b1c98;
    29: initial_rc = 64'h265293b0e47ce88a;
    30: initial_rc = 64'h999a649b69b9d32f;
    31: initial_rc = 64'h64b0a186698e01d3;
    32: initial_rc = 64'hee0b22d0dfae8bb8;
    33: initial_rc = 64'h4fd53e50ca04a7ee;
    34: initial_rc = 64'h5762bfe181f25047;
    35: initial_rc = 64'hf51593e2beb5e3bd;
    36: initial_rc = 64'h1e5e2b5760e32477;
    37: initial_rc = 64'h622462a1f9aaaeed;
    38: initial_rc = 64'haa284b3ecdb222ae;
    39: initial_rc = 64'h63c8e72f542bf3fc;
    40: initial_rc = 64'h3ba588cacb43b5e0;
    41: initial_rc = 64'h23eda6f3c99150dd;
    42: initial_rc = 64'haad3bea4baac9a5a;
    43: initial_rc = 64'he9da8d699b94184a;
    44: initial_rc = 64'hcdb13f4cd93e024c;
    45: initial_rc = 64'h902cbd0956f655e3;
    46: initial_rc = 64'h5b4e40ffc759532f;
    47: initial_rc = 64'hde795c20a2357af7;
    default: begin $error("constant index"); initial_rc = 64'h0; end
  endcase
endfunction
function automatic logic [63:0] terminal_rc(input integer round, input integer i);
  case (round * 12 + i)
    0: terminal_rc = 64'h7b72c539e0ea4c6e;
    1: terminal_rc = 64'h144573dae2ce9976;
    2: terminal_rc = 64'h802028b68f35fc88;
    3: terminal_rc = 64'h6d36c5022c4fe7c2;
    4: terminal_rc = 64'ha205d0ffa9b9def3;
    5: terminal_rc = 64'hf6e7e38b1ea6ba2f;
    6: terminal_rc = 64'h34f7909ae5258d64;
    7: terminal_rc = 64'hb0464d9d77b97fca;
    8: terminal_rc = 64'h64ddb9d5de7e00a6;
    9: terminal_rc = 64'h0ed0d75c27975d97;
    10: terminal_rc = 64'h1cbb36f11127338b;
    11: terminal_rc = 64'h6673e505cfd0b6ba;
    12: terminal_rc = 64'h605f902830872e01;
    13: terminal_rc = 64'h3fd5eb927e95fe4f;
    14: terminal_rc = 64'he81025b5a24c69cd;
    15: terminal_rc = 64'hf7d0ce75de23f74e;
    16: terminal_rc = 64'hf39942b6a8585089;
    17: terminal_rc = 64'h6d808a08f7b71df6;
    18: terminal_rc = 64'hf8806b6588f49a8b;
    19: terminal_rc = 64'h57df2d8c2a32107a;
    20: terminal_rc = 64'h16e7c2074d654a2d;
    21: terminal_rc = 64'h213de241fcf33835;
    22: terminal_rc = 64'hb0f2b8905a0976f6;
    23: terminal_rc = 64'hd8e3cf2bbd355417;
    24: terminal_rc = 64'he498691679d9330f;
    25: terminal_rc = 64'h763b45d2a3821b28;
    26: terminal_rc = 64'h0908bf65eb0a1f0d;
    27: terminal_rc = 64'h7691eb2d194b24f4;
    28: terminal_rc = 64'h0e43551233ae13b2;
    29: terminal_rc = 64'h93c393dbfc2fe76f;
    30: terminal_rc = 64'h98f607485d48cdea;
    31: terminal_rc = 64'he3d95f30309819c0;
    32: terminal_rc = 64'h1ef581a93eaf6acf;
    33: terminal_rc = 64'h0b24c1b7a030fca4;
    34: terminal_rc = 64'h624370be5670b327;
    35: terminal_rc = 64'h5f1e28615a11e486;
    36: terminal_rc = 64'hfe04051f909e042b;
    37: terminal_rc = 64'h7257e5b147fd3803;
    38: terminal_rc = 64'he6ae134bb82f2e78;
    39: terminal_rc = 64'h5711fd5cf4784511;
    40: terminal_rc = 64'hf83a42660c08c0bc;
    41: terminal_rc = 64'h2cd8c96d9a3ce855;
    42: terminal_rc = 64'h7d2ffb1bb0e17271;
    43: terminal_rc = 64'h85ae1528caea3811;
    44: terminal_rc = 64'h52a345d5c7adb0b8;
    45: terminal_rc = 64'h504c4c51f3faee94;
    46: terminal_rc = 64'hbce34a649cfccaf9;
    47: terminal_rc = 64'he0a3389266fb6dc9;
    default: begin $error("constant index"); terminal_rc = 64'h0; end
  endcase
endfunction
