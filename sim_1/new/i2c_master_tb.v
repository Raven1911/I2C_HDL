`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 08/23/2025 11:10:22 PM
// Design Name: 
// Module Name: i2c_master_tb
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////



module i2c_master_tb;
   reg clk, resetn;
   reg [7:0] din;
   reg [15:0] dvsr;
   reg [2:0] cmd;
   reg wr_i2c;
   wire scl;
   tri sda;
   wire ready, done_tick, ack;
   wire [7:0] dout;

   // pullup cho SDA line
   pullup(scl);
   pullup(sda);

   // DUT
   i2c_master dut (
      .clk(clk), .resetn(resetn),
      .din(din), .dvsr(dvsr),
      .cmd(cmd), .wr_i2c(wr_i2c),
      .scl(scl), .sda(sda),
      .ready(ready), .done_tick(done_tick), .ack(ack),
      .dout(dout)
   );

   //------------------------------------------------
   // Clock generator: 100 MHz
   //------------------------------------------------
   initial begin
      clk = 0;
      forever #5 clk = ~clk; // 10ns = 100 MHz
   end

   //------------------------------------------------
   // Stimulus
   //------------------------------------------------
   initial begin
      resetn = 0;
      wr_i2c = 0;
      din = 0;
      cmd = 0;
      dvsr = 16'd250; // set để scl ~ 100 kHz nếu clk=100 MHz
      #100;
      resetn = 1;

    //   // 1) Gửi START
      repeat(1)@(posedge clk);
      wr_i2c = 1;
      cmd = 3'b000; // START
      repeat(1)@(posedge clk);
      wr_i2c = 0;

       // chờ sẵn sàng
    
      repeat(1)@(posedge clk);
      wait (ready == 1'b1);
    //   // 2) Gửi địa chỉ 7bit + bit write
    //   // Địa chỉ = 0x50 => 7'h50, bit0=0 (write)
      din = {7'h50, 1'b0};
      repeat(1)@(posedge clk);
      wr_i2c = 1;
      cmd = 3'b001; // WRITE
      repeat(50)@(posedge clk);
      wait (ready == 1'b1);
      wr_i2c = 0;

      repeat(1)@(posedge clk);
      wait (ready == 1'b1);
    //   // 3) Gửi 1 byte dữ liệu, ví dụ 0xA5
      din = 8'hA5;
      repeat(1)@(posedge clk);
      wr_i2c = 1;
      cmd = 3'b001; // WRITE
      repeat(1)@(posedge clk);
      wr_i2c = 0;

    //   wait(done_tick);

    //   // 4) STOP
    //   @(posedge clk);
    //   wr_i2c = 1;
    //   cmd = 3'b011; // STOP
    //   @(posedge clk);
    //   wr_i2c = 0;

    //   #1000;
    //   $stop;
   end

   //------------------------------------------------
   // Simple I2C slave model (ACK everything)
   //------------------------------------------------
   reg sda_slave_drive;
   assign sda = sda_slave_drive ? 1'b0 : 1'bz;
   initial begin
      sda_slave_drive = 0;
      forever begin
         // chờ bit ACK (sau 8 bits data)
        repeat(9)@(negedge scl);
         if (sda) begin
            // Sau khi master thả SDA, slave kéo xuống để ACK
            @(posedge scl);
            sda_slave_drive = 1; // ACK = 0
            @(negedge scl);
            sda_slave_drive = 0; // nhả line
         end
      end
   end

endmodule
