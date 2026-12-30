`timescale 1ns / 1ps
module tb_axi_pplm_h2o_decode;
    reg         clk = 0;
    reg         rst_n = 0;
    reg  [7:0]  awaddr = 0;
    reg         wren = 0;
    reg  [31:0] wdata = 0;
    reg  [3:0]  wstrb = 4'hF;
    reg         hw_flt = 0;

    wire [15:0] m_dot;
    wire [7:0]  mode_id;
    wire [15:0] flt_mask;
    wire [15:0] cycles;
    wire        crowbar;
    wire        gate_a, gate_b;

    axi_pplm_h2o_decode dut (
        .s_axi_aclk(clk), .s_axi_aresetn(rst_n),
        .axi_awaddr(awaddr), .slv_reg_wren(wren),
        .s_axi_wdata(wdata), .s_axi_wstrb(wstrb),
        .hw_interlock_fault(hw_flt),
        .h2o_m_dot_mg_s(m_dot), .propellant_mode_id(mode_id),
        .pplm_fault_mask(flt_mask), .phase_offset_cycles(cycles),
        .pplm_hw_crowbar_trip(crowbar),
        .bank_a_gate_en(gate_a), .bank_b_gate_en(gate_b)
    );

    always #5 clk = ~clk;

    task axi_write(input [7:0] addr, input [31:0] data);
        begin
            @(posedge clk);
            awaddr <= addr; wdata <= data; wren <= 1'b1;
            @(posedge clk);
            wren <= 1'b0;
            @(posedge clk);
        end
    endtask

    initial begin
        #20 rst_n = 1;
        // 1. Write 73 kW H2O_HELICON_MHD command words from R5F firmware
        axi_write(8'h2C, 32'h02220600);
        axi_write(8'h30, 32'h000000F2);
        if (m_dot !== 16'd546 || mode_id !== 8'h06 || cycles !== 16'd242 || gate_a !== 1'b1) begin
            $display("FAIL: Nominal 73 kW decode mismatch!");
            $finish_and_return(1);
        end
        $display("PASS [73 kW Nominal]: mode=0x%02X | m_dot=%0d mg/s | cycles=%0d | gates=%b%b",
                 mode_id, m_dot, cycles, gate_a, gate_b);

        // 2. Inject ceramic liner over-temp fault bit (0x0001 in upper half of 0x30)
        axi_write(8'h30, 32'h000100F2);
        if (crowbar !== 1'b1 || gate_a !== 1'b0 || gate_b !== 1'b0) begin
            $display("FAIL: Crowbar did not blank gates on fault_mask!");
            $finish_and_return(1);
        end
        $display("PASS [Fault Blank]:   fault_mask=0x%04X | crowbar=%b | gates=%b%b",
                 flt_mask, crowbar, gate_a, gate_b);
        $finish;
    end
endmodule
