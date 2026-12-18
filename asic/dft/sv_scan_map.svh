// Auto-generated physical scan-chain index map (N = 181)
`ifndef SV_SCAN_MAP_SVH
`define SV_SCAN_MAP_SVH

localparam int LOGICAL_TO_PHYS_IDX [0:180] = '{0, 15, 16, 11, 2, 4, 3, 5, 7, 6, 8, 14, 13, 10, 12, 9, 17, 18, 19, 20, 21, 23, 22, 48, 47, 38, 45, 28, 29, 24, 25, 26, 27, 31, 30, 32, 33, 34, 35, 37, 36, 46, 44, 43, 39, 42, 41, 40, 178, 1, 91, 88, 85, 65, 68, 81, 84, 67, 72, 73, 74, 71, 78, 76, 75, 77, 89, 86, 90, 79, 83, 69, 82, 50, 64, 49, 54, 55, 63, 62, 53, 51, 52, 61, 60, 59, 56, 57, 58, 93, 92, 87, 94, 80, 70, 66, 95, 166, 163, 167, 168, 176, 175, 169, 170, 172, 171, 173, 174, 161, 162, 164, 165, 177, 106, 99, 100, 97, 98, 104, 102, 103, 101, 105, 107, 108, 111, 112, 113, 114, 115, 120, 118, 119, 110, 116, 96, 109, 117, 149, 148, 150, 122, 180, 127, 131, 129, 128, 134, 130, 136, 135, 137, 138, 140, 143, 139, 144, 142, 141, 145, 146, 147, 133, 125, 124, 123, 132, 155, 157, 156, 158, 154, 160, 159, 152, 179, 151, 153, 121, 126};

function automatic logic [180:0] permute_logical_to_phys(input logic [180:0] log_vec);
    logic [180:0] out_v;
    out_v = '0;
    for (int k = 0; k < 181; k++) begin
        out_v[LOGICAL_TO_PHYS_IDX[k]] = log_vec[k];
    end
    return out_v;
endfunction

function automatic logic [180:0] unpermute_phys_to_logical(input logic [180:0] phys_vec);
    logic [180:0] out_v;
    out_v = '0;
    for (int k = 0; k < 181; k++) begin
        out_v[k] = phys_vec[LOGICAL_TO_PHYS_IDX[k]];
    end
    return out_v;
endfunction

`endif // SV_SCAN_MAP_SVH
