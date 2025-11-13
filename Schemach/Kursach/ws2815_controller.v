// Модуль управления адресной светодиодной лентой WS2815
// Для ПЛИС с тактовой частотой 100 МГц (период 10 нс)

module ws2815_controller (
    input wire clk,           // Тактовый сигнал (100 МГц)
    input wire rst,           // Сигнал сброса (активный высокий)
    input wire start,         // Сигнал начала передачи
    input wire [23:0] color,  // Цвет в формате GRB (8 бит зеленый, 8 бит красный, 8 бит синий)
    output reg data_out,      // Выходной сигнал данных для ленты
    output reg busy           // Флаг занятости (1 - передача в процессе)
);

// =============================================================================
// ПАРАМЕТРЫ И КОНСТАНТЫ ПРОТОКОЛА WS2815
// =============================================================================

// Все временные параметры в тактах при 100 МГц (1 такт = 10 нс)
localparam T0H = 40;     // Длительность HIGH для бита '0' (400 нс)
localparam T0L = 85;     // Длительность LOW для бита '0' (850 нс)
localparam T1H = 80;     // Длительность HIGH для бита '1' (800 нс)  
localparam T1L = 45;     // Длительность LOW для бита '1' (450 нс)
localparam RESET = 5000; // Длительность сброса (50 мкс)

localparam BITS_PER_LED = 24; // 24 бита на светодиод (GRB)
localparam STATE_IDLE = 2'b00;
localparam STATE_SEND = 2'b01;
localparam STATE_RESET = 2'b10;

// =============================================================================
// ВНУТРЕННИЕ РЕГИСТРЫ И ПРОВОДА
// =============================================================================

reg [1:0] state;              // Текущее состояние автомата
reg [23:0] shift_reg;         // Сдвиговый регистр для данных
reg [4:0] bit_counter;        // Счетчик битов (0-23)
reg [15:0] timer;             // Таймер для отсчета временных интервалов
reg current_bit;              // Текущий передаваемый бит

// =============================================================================
// КОНЕЧНЫЙ АВТОМАТ УПРАВЛЕНИЯ
// =============================================================================

always @(posedge clk or posedge rst) begin
    if (rst) begin
        // Сброс всех регистров
        state <= STATE_IDLE;
        data_out <= 1'b0;
        busy <= 1'b0;
        shift_reg <= 24'h0;
        bit_counter <= 5'h0;
        timer <= 16'h0;
        current_bit <= 1'b0;
    end else begin
        case (state)
            
            // =============================================================
            // СОСТОЯНИЕ ОЖИДАНИЯ
            // =============================================================
            STATE_IDLE: begin
                data_out <= 1'b0;
                busy <= 1'b0;
                timer <= 16'h0;
                
                if (start) begin
                    // Начинаем передачу - загружаем данные в сдвиговый регистр
                    state <= STATE_SEND;
                    busy <= 1'b1;
                    shift_reg <= color;           // Загружаем цвет GRB
                    bit_counter <= 5'h0;          // Начинаем с бита 0
                    current_bit <= color[23];     // Берем старший бит
                    timer <= 16'h0;               // Сбрасываем таймер
                end
            end
            
            // =============================================================
            // СОСТОЯНИЕ ПЕРЕДАЧИ ДАННЫХ
            // =============================================================
            STATE_SEND: begin
                timer <= timer + 1;  // Инкрементируем таймер
                
                // Определяем, какой бит передаем и формируем сигнал
                if (current_bit == 1'b0) begin
                    // Передача бита '0'
                    if (timer < T0H) begin
                        data_out <= 1'b1;  // Фаза HIGH для '0'
                    end else if (timer < (T0H + T0L)) begin
                        data_out <= 1'b0;  // Фаза LOW для '0'
                    end else begin
                        // Завершили передачу одного бита
                        if (bit_counter == (BITS_PER_LED - 1)) begin
                            // Передали все 24 бита - переходим к сбросу
                            state <= STATE_RESET;
                            timer <= 16'h0;
                            data_out <= 1'b0;
                        end else begin
                            // Переходим к следующему биту
                            bit_counter <= bit_counter + 1;
                            shift_reg <= {shift_reg[22:0], 1'b0};  // Сдвигаем регистр
                            current_bit <= shift_reg[22];          // Берем следующий бит
                            timer <= 16'h0;                       // Сбрасываем таймер
                        end
                    end
                end else begin
                    // Передача бита '1'
                    if (timer < T1H) begin
                        data_out <= 1'b1;  // Фаза HIGH для '1'
                    end else if (timer < (T1H + T1L)) begin
                        data_out <= 1'b0;  // Фаза LOW для '1'
                    end else begin
                        // Завершили передачу одного бита
                        if (bit_counter == (BITS_PER_LED - 1)) begin
                            // Передали все 24 бита - переходим к сбросу
                            state <= STATE_RESET;
                            timer <= 16'h0;
                            data_out <= 1'b0;
                        end else begin
                            // Переходим к следующему биту
                            bit_counter <= bit_counter + 1;
                            shift_reg <= {shift_reg[22:0], 1'b0};  // Сдвигаем регистр
                            current_bit <= shift_reg[22];          // Берем следующий бит
                            timer <= 16'h0;                       // Сбрасываем таймер
                        end
                    end
                end
            end
            
            // =============================================================
            // СОСТОЯНИЕ СБРОСА (RESET)
            // =============================================================
            STATE_RESET: begin
                data_out <= 1'b0;  // Держим линию в LOW
                timer <= timer + 1;
                
                if (timer >= RESET) begin
                    // Завершили сброс - возвращаемся в ожидание
                    state <= STATE_IDLE;
                    busy <= 1'b0;
                end
            end
            
            default: begin
                state <= STATE_IDLE;
            end
        endcase
    end
end

endmodule