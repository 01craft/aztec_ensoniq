/// @brief 
class Logger {
  construct new() {  
    _fs = Filesystem.new("C:\\Projects")
    _fs.create("output.log",Filetype.TXT,0)
    _f = File.new(_fs, "output.log")
  }
  
  logHistory() {
    var end = History.size - 1
    if (History.markedEntry != -1) {
      end = History.markedEntry - 1
    }
    for (i in end..0) {
      _f.write(History[i].formatString("{K}/{PC} - A={A}, X={X}, Y={Y} - {instruction}\n"))
    }
    History.markedEntry = 0
  }
}

class EventHandler {
  static init() {
    __logger = Logger.new()
  }
  
  static onFrameComplete() {
    __logger.logHistory()
  }

  static onBreakpoint() {
  }
}

EventHandler.init()



// When using the index operator to access a historical entry, the following fields can be read:
// A – Accumulator.
// X – X register.
// Y – Y register.
// PC – the Program Counter
// SP – the Stack Pointer
// P – the processor flags
// DP – the Direct Page register
// K – the Program Bank Register. This can also be accessed through the PBR alias.
// DBR – the Data Bank Register.
// emulationMode – a Bool value that will be true if emulation mode was enabled.
// bytes – a raw byte array containing the CPU opcode and operand.
// opcode – a string containing the opcode name.
// operand – a string containing the operand, if any, for the instruction.
// instruction – a string representing the full instruction (opcode + operand).

// more detail
class Logger {
  construct new() {  
    _fs = Filesystem.new("C:\\Projects")
    _fs.create("output.log",Filetype.TXT,0)
    _f = File.new(_fs, "output.log")
  }
  
  logHistory() {
    var end = History.size - 1
    if (History.markedEntry != -1) {
      end = History.markedEntry - 1
    }
    for (i in end..0) {
      _f.write(History[i].formatString("{K}/{PC} - A={A}, X={X}, Y={Y} - {instruction} SP={SP} P={P} B={DBR} DP={DP}\n"))
    }
    History.markedEntry = 0
  }
}

class EventHandler {
  static init() {
    __logger = Logger.new()
  }
  
  static onFrameComplete() {
    __logger.logHistory()
  }

  static onBreakpoint() {
  }
}

EventHandler.init()