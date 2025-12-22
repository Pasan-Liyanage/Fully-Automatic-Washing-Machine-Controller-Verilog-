# Fully Automatic Washing Machine Controller (Verilog HDL)

This repository contains the complete design, Verilog HDL code, simulation testbenches, and documentation for a **Fully Automatic Washing Machine Controller** project. The goal is to model and simulate the digital control logic of a modern washing machine using modular, synthesizable Verilog, with a focus on mastering finite state machine (FSM) design, timing control, and hardware simulation.

## 🚀 Quick Start

**👉 NEW TO THIS PROJECT? START HERE: [START_HERE.md](START_HERE.md) 👈**

This guide will walk you through everything you need to know!

### Complete Documentation Guide:
1. **[START_HERE.md](START_HERE.md)** - 🎯 Project overview and your action plan
2. **[GETTING_STARTED.md](GETTING_STARTED.md)** - 📖 Complete beginner's guide  
3. **[DEVELOPMENT.md](DEVELOPMENT.md)** - 🛠️ Step-by-step development workflow
4. **[QUICK_REFERENCE.md](QUICK_REFERENCE.md)** - ⚡ Code templates and quick commands
5. **[Test Matrix](docs/testplan/test_matrix.md)** - ✅ Testing strategy and test cases

## Features
- Modular Verilog implementation of the washing machine controller
- Clear FSM-based control logic for all washing cycles (fill, wash, rinse, spin, done)
- Parameterized timing for each operation
- Simulated sensor and actuator interfaces
- Comprehensive testbench for functional verification
- Waveform outputs for easy debugging and demonstration

## Project Structure
```
.
├── src/                    # Verilog source files (RTL)
│   ├── controller/         # Main FSM controller
│   │   └── wm_controller.v
│   ├── timer/              # Timer module
│   │   └── wm_timer.v
│   └── top/                # Top-level integration
│       └── wm_top.v
├── tb/                     # Testbenches
│   ├── unit/               # Unit tests for individual modules
│   │   ├── controller_tb.v
│   │   └── timer_tb.v
│   ├── system/             # System-level integration tests
│   │   └── wm_system_tb.v
│   └── scripts/            # Simulation scripts
│       └── run_iverilog.sh
├── docs/                   # Documentation
│   ├── diagrams/           # Block and FSM diagrams
│   ├── report/             # Project reports
│   └── testplan/           # Test plans and matrices
│       └── test_matrix.md
├── sim/                    # Simulation outputs
│   ├── waves/              # Waveform files (.vcd)
│   └── logs/               # Simulation logs
├── GETTING_STARTED.md      # Comprehensive beginner's guide
├── DEVELOPMENT.md          # Development workflow and best practices
└── README.md               # This file
```

## Getting Started

### Prerequisites
- **Verilog Simulator**: Icarus Verilog (iverilog) - recommended for beginners
- **Waveform Viewer**: GTKWave
- **Text Editor**: VS Code, Vim, or any text editor

### Installation (Ubuntu/Debian)
```bash
sudo apt-get update
sudo apt-get install iverilog gtkwave
```

### Installation (macOS)
```bash
brew install icarus-verilog gtkwave
```

### Quick Start Guide

1. **Clone the repository**
   ```bash
   git clone https://github.com/Pasan-Liyanage/Fully-Automatic-Washing-Machine-Controller-Verilog-.git
   cd Fully-Automatic-Washing-Machine-Controller-Verilog-
   ```

2. **Read the documentation**
   ```bash
   # Comprehensive getting started guide
   cat GETTING_STARTED.md
   
   # Development workflow
   cat DEVELOPMENT.md
   ```

3. **Start with the timer module** (easiest to implement first)
   ```bash
   # Edit the timer module
   vim src/timer/wm_timer.v
   
   # Create the testbench
   vim tb/unit/timer_tb.v
   ```

4. **Run simulations**
   ```bash
   # Make script executable
   chmod +x tb/scripts/run_iverilog.sh
   
   # Run all tests
   ./tb/scripts/run_iverilog.sh
   
   # Or compile and run manually
   iverilog -o sim/timer_test src/timer/wm_timer.v tb/unit/timer_tb.v
   vvp sim/timer_test
   gtkwave sim/waves/timer_tb.vcd
   ```

## Implementation Roadmap

### Phase 1: Timer Module ⏱️
- [ ] Implement `src/timer/wm_timer.v`
- [ ] Create `tb/unit/timer_tb.v`
- [ ] Test and verify countdown functionality
- [ ] Document and commit

### Phase 2: Controller Module 🎛️
- [ ] Design FSM state diagram
- [ ] Implement `src/controller/wm_controller.v`
- [ ] Create `tb/unit/controller_tb.v`
- [ ] Test all state transitions
- [ ] Verify outputs for each state

### Phase 3: Top-Level Integration 🔗
- [ ] Implement `src/top/wm_top.v`
- [ ] Connect timer and controller
- [ ] Create `tb/system/wm_system_tb.v`
- [ ] Run complete wash cycle tests

### Phase 4: Documentation 📚
- [ ] Create FSM diagram (`docs/diagrams/fsm.png`)
- [ ] Create block diagram (`docs/diagrams/block_diagram.png`)
- [ ] Write project report (`docs/report/report.pdf`)

## Learning Outcomes
- Mastery of FSM and sequential logic design in Verilog
- Experience with modular HDL coding and simulation
- Practical understanding of digital system integration and verification
- Test-driven development for hardware design
- Waveform analysis and debugging skills

## Resources

### Documentation in This Repo
- 📖 [GETTING_STARTED.md](GETTING_STARTED.md) - Complete beginner's guide
- 🛠️ [DEVELOPMENT.md](DEVELOPMENT.md) - Development workflow
- ✅ [Test Matrix](docs/testplan/test_matrix.md) - Testing strategy

### External Resources
- [ASIC World - Verilog Tutorial](http://www.asic-world.com/verilog/index.html)
- [HDLBits - Verilog Practice](https://hdlbits.01xz.net/)
- [Icarus Verilog Documentation](http://iverilog.icarus.com/)
- [GTKWave Documentation](http://gtkwave.sourceforge.net/)

## Development Workflow

1. **Design** → Plan your module on paper first
2. **Code** → Implement in Verilog
3. **Test** → Write comprehensive testbench
4. **Simulate** → Run with iverilog/vvp
5. **Debug** → Analyze waveforms with GTKWave
6. **Iterate** → Refine until tests pass
7. **Document** → Add comments and diagrams
8. **Commit** → Version control your progress

## Tips for Success

✅ **DO:**
- Start with the timer module (it's the simplest)
- Test each module thoroughly before integration
- Use waveforms to visualize and debug
- Comment your code clearly
- Follow the test matrix in `docs/testplan/test_matrix.md`

❌ **DON'T:**
- Try to implement everything at once
- Skip writing testbenches
- Use blocking assignments in sequential blocks
- Forget to initialize signals in testbenches

## Contributing

Feel free to:
- Open issues for questions or bugs
- Submit pull requests for improvements
- Share your implementation approaches
- Help others in discussions

## License

This project is for educational purposes. Feel free to use and modify for learning.

***

## 📞 Support

- **Questions?** Check [GETTING_STARTED.md](GETTING_STARTED.md) first
- **Stuck?** Review [DEVELOPMENT.md](DEVELOPMENT.md) for troubleshooting
- **Need help?** Open an issue with your question

*This project was developed as part of an academic course to demonstrate practical digital design skills using Verilog HDL. Happy coding! 🚀*
