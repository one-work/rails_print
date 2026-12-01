# 此模块专为页模式设计，暂不考虑标准模式
class BaseEsc
  ALIGN = {
    'left' => [0x1b, 0x61, 0x00],  # 左对齐
    'center' => [0x1b, 0x61, 0x01],  # 居中对齐
    'right' => [0x1b, 0x61, 0x02]  # 右对齐
  }.freeze

  CLEAR = [0x1b, 0x40]  # 清除模式
  CTL_LF = [0x0d, 0x0a]  # 换行
  CTL_END = [0x1b, 0x4a, 0x50]  # 走纸并换行

  CTL_FF = [ 0x0c ]                   # Form feed
  CTL_CR = [ 0x0d ]                   # Carriage return
  CTL_HT = [ 0x09 ]                   # Horizontal tab
  CTL_VT = [ 0x0b ]                   # Vertical tab

  # Code Pages
  CP_SET = [ 0x1b, 0x74 ]	      		   # Set Code Page

  # Text formating
  TXT_NORMAL = [0x1d, 0x21, 0x00]        # Normal text
  TXT_BIG = [0x1d, 0x21, 0x11]
  TXT_HIGH = [0x1d, 0x21, 0x01]
  TXT_PAD = [0x1b, 0x33, 0x40]  # 设置行间距
  TXT_UNDERL_OFF = [ 0x1b, 0x2d, 0x00 ]        # Underline font OFF
  TXT_BOLD_OFF = [ 0x1b, 0x45, 0x00 ]        # Bold font OFF
  TXT_ALIGN_LT =
  TXT_ALIGN_CENTER =
  TXT_ALIGN_RT =
  TXT_COLOR_BLACK = [ 0x1b, 0x72, 0x00 ]        # Default Color
  TXT_COLOR_RED = [ 0x1b, 0x72, 0x01 ]        # Alternative Color (Usually Red)

  # Barcodes
  BARCODE_FONT_A = [ 0x1d, 0x66, 0x00 ]         # Font type A for HRI barcode chars
  BARCODE_FONT_B = [ 0x1d, 0x66, 0x01 ]         # Font type B for HRI barcode chars

  attr_reader :data
  def initialize
    @data = []
    data_push *CLEAR  # 初始化打印机：清除打印缓存，各参数恢复默认值
    #set_pad
  end

  def set_pad
    data_push 0x1d, 0x4c, 0x12, 0x00  # 设置左限（左边距）：向右移动 18（0x12）点
  end

  def set_cn
    data_push 0x1c, 0x26 # 启用 16×16 点阵中文打印模式
    data_push 0x1c, 0x21, 0x00  # 中文字间距为 0 点
  end

  def partial_cut
    data_push 0x1d, 0x56, 0x01  # 半切纸（中间还有部分相连）
  end

  def break_line
    data_push *CLEAR
    data_push *CTL_LF
  end

  def line_x10
    data_push *(CTL_LF * 10)
  end

  def render
    data_push *CTL_END
    @data
  end

  def render_raw
    data_push *CTL_END
    @data.map(&:to_16_str).join
  end

  def render_0x
    data_push *CTL_END
    @data.pack('C*')
  end

  def text(data, align: '')
    data_push *CLEAR
    data_push *data.encode('gb18030').bytes
    data_push *CTL_LF
  end

  def text_high(data)
    data_push *CLEAR
    data_push *TXT_HIGH
    data_push *data.bytes
    data_push *CTL_LF
  end

  def text_wide(data)

  end

  def text_big(data)
    data_push *CLEAR
    data_push *TXT_PAD
    data_push *TXT_BIG
    data_push *data.encode('gb18030').bytes
    data_push *CTL_LF
  end

  def text_center(data)
    data_push *CLEAR
    data_push *TXT_ALIGN_CENTER
    data_push *data.encode('gb18030').bytes
    data_push *CTL_LF
  end

  def text_big_center(data)
    data_push *CLEAR
    data_push *TXT_BIG
    data_push *TXT_ALIGN_CENTER
    data_push *data.encode('gb18030').bytes
    data_push *CTL_LF
  end

  def double_width(data)
    data_push 0x1d, 0x21, 0x10, *data.bytes, *TXT_NORMAL
  end

  def underline(data)
    data_push 0x1b, 0x2d, 0x01, *data.bytes, *TXT_UNDERL_OFF
  end

  def underline2(data)
    data_push 0x1b, 0x2d, 0x02, *data.bytes, *TXT_UNDERL_OFF
  end

  def bold(data)
    data_push 0x1b, 0x45, 0x01, *data.bytes, TXT_BOLD_OFF
  end

  def left(data = '')
    data_push *TXT_ALIGN_LT, data.bytes, *TXT_ALIGN_LT
  end

  def right(data = '')
    data_push *TXT_ALIGN_RT, *data.bytes, *TXT_ALIGN_LT
  end

  def center(data = '')
    data_push *TXT_ALIGN_CENTER, *data.bytes, *TXT_ALIGN_LT
  end

  # Inverted color text
  def inverted(data)
    data_push 0x1d, 0x42, 0x01, *data.bytes, 0x1d, 0x42, 0x00
  end

  def black
    data_push *TXT_COLOR_BLACK, *data.bytes, *TXT_COLOR_BLACK
  end

  def red
    data_push *TXT_COLOR_BLACK, *data.bytes, *TXT_COLOR_RED
  end

  def qrcode(data, y: nil, align: 'left')
    data_push *CLEAR
    data_push *ALIGN[align]
    bytes = data.bytes
    #qr_type = [0x1d, 0x28, 0x6b, 0x03, 0x00, 0x31, 0x41, 0x03] # 模块类型
    qr_size = [0x1d, 0x28, 0x6b, 0x03, 0x00, 0x31, 0x43, 0x06] # 二维码模块大小
    qr_err = [0x1d, 0x28, 0x6b, 0x03, 0x00, 0x31, 0x45, 0x30] # 错误校正水平
    qr_data = [0x1d, 0x28, 0x6b, bytes.size + 3, 0x00, 0x31, 0x50, 0x30] # 二维码数据
    qr_run = [0x1d, 0x28, 0x6b, 0x03, 0x00, 0x31, 0x51, 0x30] # 打印二维码

    data_push *qr_size, *qr_err, *qr_data, *bytes, *qr_run
    data_push *(CTL_LF * 2)
  end
  
  def qrcode_right(data, y: nil)
    data_push *CLEAR
    data_push *TXT_ALIGN_RT
  end

  # 0 不显示数据，只显示条码
  # 1 数据在条码上方显示
  # 2 数据在条码下方显示
  # 3 数据在条码上下显示
  def barcode(data, position: 2, width: 3, height: 50, format: 0x02)
    text_position = [0x1d, 0x48, position]
    bar_width = [0x1d, 0x77, width ]      # Barcode Width (2 - 6)
    bar_height = [0x1d, 0x68, height]   # Barcode Height (1 - 255)
    bar_format = [0x1d, 0x6b, format]

    unless [0, 1, 2, 3].include?(position)
      raise ArgumentError("Wrong text position.")
    end
    if height && (height < 1 || height > 255)
      raise ArgumentError("Height must be in range from 1 to 255.")
    end
    if width && (width < 2 || width > 6)
      raise ArgumentError("Width must be in range from 2 to 6.")
    end

    data_push *text_position, *bar_height, *bar_width, *bar_format, *data.bytes, 0x00
  end

  def image(value, byteWidth:, height:)
    data_push(
      0x1d, 0x76, 0x30, 0x00,
      *doubleDigit(byteWidth),
      *doubleDigit(height),
      *value
    )
  end

  def dash(paper_mm = 58)
    text '-' * 32
  end

  def table_big(headers:, cols: [])
    data_push *CLEAR
    table(headers: headers, cols: [])
    dash
    data_push *TXT_HIGH
    data_push *TXT_PAD
    table(headers: {}, cols: cols, widths: headers.values)
  end

  def table(headers: {}, cols: [], widths: headers.values)
    data_push 0x1b, 0x44
    pads = []
    widths.each_with_index do |_, index|
      pads << widths[0..index].sum
    end
    data_push *pads[0..-2]
    data_push 0x00

    expand_trs([headers.keys], widths) if headers.present?
    expand_trs(cols, widths)
  end

  def expand_trs(cols, widths)
    cols.each do |col|
      expand_tr(col, widths: widths).each do |arr|
        data_push *arr
      end
    end
  end

  def expand_tr(col, widths:)
    split_cols = col.each_with_index.map do |h, index|
      if index > 0
        h = h.rjust_display(widths[index] - 1, ' ')
      end

      parts = h.split_by_display_width(widths[index] - 1)
      parts.empty? ? [''] : parts
    end

    row_count = [split_cols.map(&:size).max || 1, 1].max
    Array.new(row_count) do |i|
      row = split_cols.map { |parts| parts[i] || '' }
      row.flat_map { |cell| cell.encode('gb18030').bytes + [0x09] } + [0x0d]
    end
  end

  def cut
    data_push 0x1d, 0x56, 0x00  # 全切纸
  end

  def data_push(*data)
    @data.concat data
    self
  end

  def doubleDigit(value)
    [value % 256, (value / 256.0).floor]
  end

end
