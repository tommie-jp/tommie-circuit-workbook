// 8-40 の曲の表の始めの番地。40-grand-gen.py が書く (手で直さない)
localparam WORDS = 1414;            // 曲の表の語の数
function [10:0] start_of(input [3:0] song, input [2:0] v);   // 曲 song (0〜14) の声部 v の始めの番地
    case ({song, v})
        {4'd0, 3'd0}: start_of = 11'h000;
        {4'd0, 3'd1}: start_of = 11'h02B;
        {4'd1, 3'd0}: start_of = 11'h042;
        {4'd1, 3'd1}: start_of = 11'h081;
        {4'd1, 3'd2}: start_of = 11'h09D;
        {4'd1, 3'd3}: start_of = 11'h0B6;
        {4'd1, 3'd4}: start_of = 11'h042;
        {4'd1, 3'd5}: start_of = 11'h042;
        {4'd1, 3'd6}: start_of = 11'h081;
        {4'd1, 3'd7}: start_of = 11'h0CC;
        {4'd2, 3'd0}: start_of = 11'h14D;
        {4'd2, 3'd1}: start_of = 11'h177;
        {4'd3, 3'd0}: start_of = 11'h193;
        {4'd3, 3'd1}: start_of = 11'h1DB;
        {4'd4, 3'd0}: start_of = 11'h1FD;
        {4'd4, 3'd1}: start_of = 11'h23E;
        {4'd5, 3'd0}: start_of = 11'h262;
        {4'd5, 3'd1}: start_of = 11'h294;
        {4'd5, 3'd2}: start_of = 11'h2B6;
        {4'd6, 3'd0}: start_of = 11'h2D9;
        {4'd6, 3'd1}: start_of = 11'h329;
        {4'd7, 3'd0}: start_of = 11'h366;
        {4'd7, 3'd1}: start_of = 11'h3A9;
        {4'd8, 3'd0}: start_of = 11'h3BA;
        {4'd8, 3'd1}: start_of = 11'h3F0;
        {4'd9, 3'd0}: start_of = 11'h404;
        {4'd9, 3'd1}: start_of = 11'h439;
        {4'd10, 3'd0}: start_of = 11'h451;
        {4'd10, 3'd1}: start_of = 11'h485;
        {4'd11, 3'd0}: start_of = 11'h49C;
        {4'd11, 3'd1}: start_of = 11'h4CA;
        {4'd12, 3'd0}: start_of = 11'h4DC;
        {4'd12, 3'd1}: start_of = 11'h4FD;
        {4'd13, 3'd0}: start_of = 11'h50A;
        {4'd13, 3'd1}: start_of = 11'h540;
        {4'd14, 3'd0}: start_of = 11'h555;
        {4'd14, 3'd1}: start_of = 11'h577;
        default: start_of = 11'h585;   // 空の声部
    endcase
endfunction
