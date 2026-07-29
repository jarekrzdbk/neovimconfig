return {
    "mfussenegger/nvim-dap",
    dependencies = {
        "rcarriga/nvim-dap-ui",
        "nvim-neotest/nvim-nio",
        "theHamsta/nvim-dap-virtual-text"
    },
    config = function ()
        vim.fn.sign_define("DapBreakpoint", { text = "🛑", texthl = "", linehl = "", numhl = "" })
        vim.fn.sign_define("DapStopped", { text = "⭐️", texthl = "", linehl = "", numhl = "" })
        local dap, dapui = require("dap"), require("dapui")
        dapui.setup()

        dap.listeners.before.attach.dapui_config = function()
            dapui.open()
        end
        dap.listeners.before.launch.dapui_config = function()
            dapui.open()
        end
        dap.listeners.before.event_terminated.dapui_config = function()
            dapui.close()
        end
        dap.listeners.before.event_exited.dapui_config = function()
            dapui.close()
        end
        vim.keymap.set('n', '<F5>', dap.continue, {})
        vim.keymap.set('n', '<F8>', dap.step_over, {})
        vim.keymap.set('n', '<F7>', dap.step_into, {})
        vim.keymap.set('n', '<F12>', dap.step_out, {})
        vim.keymap.set('n', '<Leader>b', dap.toggle_breakpoint, {})

        dap.adapters.perl = {
            type = 'executable',
            command = 'bash',
            args = {'/home/jaro/.local/bin/start_language_server.sh'}
        }
        dap.configurations.perl = {
            {
                type = 'perl',
                name = 'Debug',
                request = 'launch',
                showLog = true,
                program = "${file}",
                stopOnEntry = true,
                reloadModules = true,
                --args = {'--no-audit', '--format="%6.4f"', './tests/cases/cif_molecule_001.inp'}
                --args = {'--no-audit', '-1', 'tests/cases/cif_molecule_030.inp'}
                --args = { '-1', '--preserve-stoichiometry', '--max-polymer-span=1', '--max-polymer-atoms=200', 'tests/cases/cif_molecule_049.inp'}
                --args = { '-1', '--ignore-bumps', '--preserve-stoichiometry', '--include-non-polymer-quotient-graph', 'tests/cases/cif_molecule_243.inp'}
                --args = { '--p1', '--ignore-bumps', '--one-datablock', '/home/jaro/projects/cod/cif/4/33/33/4333364.cif'}
                --args = { 'tests/trefoil.cif'}
                args = {'--neighbour-method=voronota-file', '-1', '-i', '--voronota-contacts-file=9011997_supercell.contacts.tsv', '9011997.out'}
                --args = {'cif_molecule_098.cif'}
                --args = { '--ignore-bumps', '--no-audit', '--max-polymer-span=1', 'tests/cases/cif_molecule_216.inp'}
                --args = { '--ignore-bumps', 'tests/cases/cif_molecule_512.inp'}
                --args = { '--preserve-stoichiometry', '--ignore-bumps', '--max-polymer-span=0', 'tests/cases/cif_molecule_508.inp'}
                
                --args = {'/home/jaro/projects/cod/cif/1/51/64/1516491.cif'}
               
                --args = {'test_stoichiometry.cif'}
                --args = {'cif_molecule_012_test.cif'}
                --args = {'check_stoichiometry_multiple.cif'}
                --args = {'/home/jaro/projects/cif/1/00/00/1000063.cif'}
                --args = {'testcase10.cif'}
                --args = {'--max-polymer-atoms=200', '--max-polymer-span=1', '-i', '--p1', '--merge-disorder-groups', '/home/jaro/projects/cif/1/52/23/1522303.cif'}
                --args = {'--max-polymer-atoms=200', '--max-polymer-span=1', '-i', '--p1', '--merge-disorder-groups', '/home/jaro/projects/cif/1/52/23/1522303.cif'}
                --args = {'-i', '--p1', '--merge-disorder-groups', '/home/jaro/projects/cod/cif/2/00/01/2000129.cif'}
                --args = {'testpolymer.cif'}
                --args = {'--preserve', '--ignore', 'tests/inputs/spacegroup-builder/cif/2213608.cif'}
                --args = {'--preserve', '-1', '--split', '/home/jaro/projects/cod/cif/7/22/57/7225790.cif'}
                --args = {'--ignore', '--p1', '-1', '--split', '/home/jaro/projects/cod/cif/4/51/43/4514366.cif'}
                --args = {'--ignore', '--max-polymer-span=0', '--use-special-disorder', 'tests/cases/cif_molecule_200.inp'}
                --args = {'--ignore', '--max-polymer-span=0', '--use-special-disorder', 'cif_molecule_200.cif'}
                --args = {'--ignore', '--p1', '-1', '--split', '--max-polymer-span=0', '--use-special-disorder', 'cif_molecule_255.cif'}
                --args = {'tests/cases/cif_molecule_248.inp'}
                --args = { 'tests/cases/cif_polymer_multiplicity_012.inp'}
                --args = {'test89.cif'}
				--args = { '--multiplicity-file outputs/polymers/default/7/20/71/7207129_multiplicity.txt', 'outputs/polymers/default/7/20/71/7207129.cif'}
				--args = {'1001629test.cif'}
				--args = {'7006462test.cif'}
				--args = {'7223179test.cif'}
				--args = {'7203068test.cif'}
				--args = {'4506164test.cif'}
				--args = {'outputs/polymers/summary.txt'}
				--args = {'--molecule-id=9008834_molecule_0','outputs/polymers/default/9/00/88/9008834.cgd'}
                --args = {'--revision=12300', '--summary-file=outputs/polymers/summary.txt', '--polymer-list-file=outputs/polymers/analysis/basic/summary2molecule-table.out', '--cif-folder=outputs/polymers/default/'}
                --args = { 'outputs/polymers/default/9/00/88/9008834_systre.out'}
                --args = {'outputs/polymers/analysis/basic/summary2molecule-table.out'}
                --args = {'--max-polymer-atoms=200', '--max-polymer-span=1', '-i', '--p1', '--merge-disorder-groups', '/home/jaro/projects/cif/1/01/13/1011329.cif'}
                --args = {'--max-polymer-atoms=200', '--max-polymer-span=1', '-i', '--p1', '--merge-disorder-groups', '/home/jaro/projects/cif/9/00/88/9008834.cif'}
            }
        }

        dap.adapters.gdb = {
          type = "executable",
          command = "gdb",
          args = { "--interpreter=dap", "--eval-command", "set print pretty on" },
        }

        dap.configurations.c = {
          {
            name = "Launch C program",
            type = "gdb",
            request = "launch",
            program = function()
              return vim.fn.input("Path to executable: ", vim.fn.getcwd() .. "/", "file")
            end,
            cwd = "${workspaceFolder}",
            stopAtBeginningOfMainSubprogram = false,
            args = {},
          },
          {
            name = "Attach to process",
            type = "gdb",
            request = "attach",
            program = function()
              return vim.fn.input("Path to executable: ", vim.fn.getcwd() .. "/", "file")
            end,
            pid = function()
              local name = vim.fn.input("Executable name (filter): ")
              return require("dap.utils").pick_process({ filter = name })
            end,
            cwd = "${workspaceFolder}",
          },
        }

        dap.configurations.cpp = dap.configurations.c

        dap.set_log_level 'DEBUG'
    end
}
