return {
	"akinsho/toggleterm.nvim",
	version = "*",
	cmd = { "ToggleTerm", "TermExec" },
	keys = {
		{ "<F5>", mode = { "n", "t" }, desc = "Run file" },
		{ "<S-F5>", mode = { "n", "t" }, desc = "Stop runner" },
		{ "<C-F5>", mode = { "n", "t" }, desc = "Repeat last run" },
		{ "<F6>", mode = "n", desc = "Run project" },
		{ "<leader>tr", mode = { "n", "t" }, desc = "Kill/Reset Runner" },
		{ "<leader>rr", mode = "n", desc = "Run file" },
		{ "<leader>rp", mode = "n", desc = "Run project" },
		{ "<leader>rs", mode = "n", desc = "Stop" },
		{ "<leader>rl", mode = "n", desc = "Repeat last" },
		{ "<leader>ro", mode = "n", desc = "Toggle output" },
		{ "<C-`>", mode = { "n", "t" }, desc = "Toggle terminal" },
		{ "<C-\\>", mode = { "n", "t" }, desc = "Toggle terminal" },
	},
	config = function()
		local toggleterm = require("toggleterm")
		local cache_dir = vim.fn.stdpath("cache")
		vim.fn.mkdir(cache_dir, "p")

		vim.api.nvim_create_autocmd({ "TermOpen", "WinEnter", "BufEnter" }, {
			group = vim.api.nvim_create_augroup("user_toggleterm_insert", { clear = true }),
			pattern = "term://*",
			callback = function()
				vim.schedule(function()
					if vim.bo.buftype == "terminal" then
						vim.cmd("startinsert")
					end
				end)
			end,
		})

		toggleterm.setup({
			size = 12,
			shade_terminals = false,
			start_in_insert = true,
			direction = "horizontal",
			close_on_exit = false,
			shell = vim.o.shell,
			auto_scroll = true,
		})

		local Terminal = require("toggleterm.terminal").Terminal
		local runner = Terminal:new({
			hidden = true,
			direction = "horizontal",
			close_on_exit = false,
			on_open = function(term)
				vim.cmd("startinsert!")
				vim.api.nvim_set_current_win(term.window)
			end,
		})

		local last_cmd = nil

		local function focus_runner()
			if runner.window and vim.api.nvim_win_is_valid(runner.window) then
				vim.api.nvim_set_current_win(runner.window)
				vim.cmd("startinsert!")
			end
		end

		local function run_cmd(cmd, msg)
			last_cmd = cmd
			if msg then
				vim.notify(msg, vim.log.levels.INFO)
			end
			runner.dir = vim.fn.getcwd()
			if not runner:is_open() then
				runner:open()
			end
			vim.defer_fn(function()
				runner:send("clear && " .. cmd, true)
				vim.defer_fn(focus_runner, 50)
			end, 100)
		end

		local function kill_runner()
			if runner then
				runner:shutdown()
				vim.notify("Runner terminal killed", vim.log.levels.INFO)
			end
		end

		local function find_project_root()
			local current_file = vim.fn.expand("%:p")
			if current_file == "" then
				return vim.fn.getcwd()
			end
			local root = vim.fs.root(current_file, {
				"CMakeLists.txt", "Makefile", "makefile", "Cargo.toml",
				"pom.xml", "build.gradle", "build.gradle.kts", "gradlew",
				"Package.swift", "package.json", "go.mod", ".git",
			})
			return root or vim.fn.getcwd()
		end

		local function detect_pm(cwd)
			local has = function(f) return vim.fn.filereadable(cwd .. "/" .. f) == 1 end
			if has("bun.lockb") or has("bun.lock") then
				return "bun"
			elseif has("pnpm-lock.yaml") then
				return "pnpm"
			end
			return "npm"
		end

		local function detect_web_port(cwd)
			local port = 3000
			local vite_files = vim.fn.glob(cwd .. "/vite.config.*", true, true)
			if #vite_files > 0 then
				port = 5173
				local ok, content = pcall(vim.fn.readfile, vite_files[1])
				if ok and content then
					for _, line in ipairs(content) do
						local p = line:match("port:%s*(%d+)")
						if p then return p end
					end
				end
			end
			if vim.fn.filereadable(cwd .. "/angular.json") == 1 then
				port = 4200
			end
			if vim.fn.filereadable(cwd .. "/package.json") == 1 then
				local ok, content = pcall(vim.fn.readfile, cwd .. "/package.json")
				if ok and content then
					for _, line in ipairs(content) do
						local p = line:match("PORT=(%d+)") or line:match("%-%-port%s+(%d+)")
						if p then return p end
					end
				end
			end
			return port
		end

		local function run()
			local cwd = find_project_root()
			local has = function(f) return vim.fn.filereadable(cwd .. "/" .. f) == 1 end

			local file = vim.fn.expand("%:p")
			local name = vim.fn.expand("%:t")
			local stem = vim.fn.expand("%:t:r")
			local dir = vim.fn.expand("%:p:h")
			local ext = vim.fn.expand("%:e"):lower()

			if vim.bo.modified and vim.bo.buftype == "" then
				vim.cmd("silent write")
			end

			if has("CMakeLists.txt") then
				local script_path = cache_dir .. "/runner_cmake.sh"
				vim.fn.writefile({
					"#!/bin/bash",
					"set -e",
					"cd " .. vim.fn.shellescape(cwd),
					'if [ ! -f "build/CMakeCache.txt" ]; then',
					"  cmake -B build -DCMAKE_EXPORT_COMPILE_COMMANDS=ON",
					"fi",
					"cmake --build build --parallel",
					'EXE=$(find build -maxdepth 3 -type f -perm +111 2>/dev/null | grep -vE "CMake|cmake|make|test|Compiler|/\\." | head -n 1)',
					'APP=$(find build -maxdepth 3 -type d -name "*.app" 2>/dev/null | head -n 1)',
					'if [ -n "$APP" ]; then open "$APP"; elif [ -n "$EXE" ]; then "$EXE"; else echo "Build complete"; fi',
				}, script_path)
				run_cmd("bash " .. vim.fn.shellescape(script_path), "CMake Quick Run")
				return
			end

			if has("Makefile") or has("makefile") then
				local script_path = cache_dir .. "/runner_make.sh"
				vim.fn.writefile({
					"#!/bin/bash",
					"set -e",
					"cd " .. vim.fn.shellescape(cwd),
					'if grep -q "^run:" Makefile 2>/dev/null || grep -q "^run:" makefile 2>/dev/null; then',
					"  make run",
					"else",
					"  make -j$(sysctl -n hw.ncpu 2>/dev/null || nproc)",
					'  EXE=$(find . -maxdepth 2 -type f -perm +111 2>/dev/null | grep -vE "Makefile|makefile|/\\." | head -n 1)',
					'  if [ -n "$EXE" ]; then "$EXE"; else echo "Build complete"; fi',
					"fi",
				}, script_path)
				run_cmd("bash " .. vim.fn.shellescape(script_path), "Make Build & Run")
				return
			end

			if has("Cargo.toml") then
				run_cmd("cd " .. vim.fn.shellescape(cwd) .. " && cargo run", "Cargo Run")
				return
			end

			if has("build.gradle") or has("build.gradle.kts") then
				local gradlew = has("gradlew") and "./gradlew" or "gradle"
				run_cmd("cd " .. vim.fn.shellescape(cwd) .. " && " .. gradlew .. " run", "Gradle Run")
				return
			end

			if has("pom.xml") then
				run_cmd("cd " .. vim.fn.shellescape(cwd) .. " && mvn compile exec:java", "Maven Run")
				return
			end

			if has("Package.swift") then
				run_cmd("cd " .. vim.fn.shellescape(cwd) .. " && swift run", "Swift Package Run")
				return
			end

			if has("package.json") then
				local pm = detect_pm(cwd)
				local port = detect_web_port(cwd)
				vim.ui.select({ "Google Chrome", "Safari", "Do not open" }, {
					prompt = "Open localhost:" .. port .. "?",
				}, function(choice)
					if not choice then
						return
					end
					local open_cmd = ""
					local sep = " && "
					if choice == "Google Chrome" or choice == "Safari" then
						open_cmd = ' && (sleep 2 && open -a "' .. choice .. '" http://localhost:' .. port .. ") &"
						sep = " "
					end
					run_cmd(
						"cd " .. vim.fn.shellescape(cwd) .. open_cmd .. sep .. "(" .. pm .. " run dev || " .. pm .. " start)",
						pm .. " run"
					)
				end)
				return
			end

			-- Single-file runners
			local out_bin = vim.fn.shellescape(cache_dir .. "/runner_out")
			local qfile = vim.fn.shellescape(file)
			local qdir = vim.fn.shellescape(dir)

			if ext == "java" then
				run_cmd("cd " .. qdir .. " && javac " .. vim.fn.shellescape(name) .. " && java " .. vim.fn.shellescape(stem), "Running " .. name)
			elseif ext == "swift" then
				run_cmd("swift " .. qfile, "Running " .. name)
			elseif ext == "c" or ext == "cpp" or ext == "cc" or ext == "cxx" or ext == "mm" then
				local compiler = (ext == "c") and "clang" or "clang++"
				local std = (ext == "c") and "-std=c11" or "-std=c++17"
				local lines = vim.fn.readfile(file, "", 50)
				local content = table.concat(lines, "\n")
				local cflags = { "-O3", "-march=native", "-ffast-math", "-I/opt/homebrew/include" }
				local lflags = { "-L/opt/homebrew/lib", "-lm" }

				if content:find("Metal/Metal.h", 1, true) or content:find("MetalKit/MetalKit.h", 1, true) then
					table.insert(lflags, "-framework Metal -framework MetalKit -framework Cocoa -framework QuartzCore")
					table.insert(cflags, "-ObjC -fobjc-arc")
				end
				if content:find("GLFW/glfw3.h", 1, true) then
					table.insert(lflags, "-lglfw -framework IOKit -framework Cocoa -framework OpenGL")
				end
				if content:find("SDL2/SDL.h", 1, true) then
					table.insert(lflags, "-lSDL2")
					if content:find("SDL2/SDL_image.h", 1, true) then
						table.insert(lflags, "-lSDL2_image")
					end
				end
				if content:find("<GLUT/glut.h>", 1, true) then
					table.insert(lflags, "-framework GLUT -framework OpenGL")
					table.insert(cflags, "-Wno-deprecated-declarations")
				elseif content:find("<GL/glut.h>", 1, true) or content:find("<GL/freeglut.h>", 1, true) then
					table.insert(lflags, "-lglut -framework OpenGL")
					table.insert(cflags, "-Wno-deprecated-declarations")
				elseif content:find("<OpenGL/", 1, true) then
					table.insert(lflags, "-framework OpenGL")
				end
				if content:find("stb_image.h", 1, true) then
					table.insert(cflags, "-DSTB_IMAGE_IMPLEMENTATION")
				end

				local flags = table.concat(cflags, " ") .. " " .. table.concat(lflags, " ")
				run_cmd("cd " .. qdir .. " && " .. compiler .. " " .. std .. " -o " .. out_bin .. " *." .. ext .. " " .. flags .. " && " .. out_bin, "Running " .. name)
			elseif ext == "ts" or ext == "tsx" then
				local runner_cmd = vim.fn.executable("bun") == 1 and "bun" or "npx tsx"
				run_cmd(runner_cmd .. " " .. qfile, "Running " .. name)
			elseif ext == "js" or ext == "jsx" or ext == "mjs" then
				local runner_cmd = vim.fn.executable("bun") == 1 and "bun" or "node"
				run_cmd(runner_cmd .. " " .. qfile, "Running " .. name)
			elseif ext == "py" then
				local py = vim.fn.executable("python3") == 1 and "python3" or "python"
				run_cmd(py .. " " .. qfile, "Running " .. name)
			elseif ext == "rs" then
				run_cmd("rustc -o " .. out_bin .. " " .. qfile .. " && " .. out_bin, "Running " .. name)
			elseif ext == "go" then
				run_cmd("go run " .. qfile, "Running " .. name)
			elseif ext == "lua" then
				run_cmd("lua " .. qfile, "Running " .. name)
			elseif ext == "sh" or ext == "bash" or ext == "zsh" then
				run_cmd("bash " .. qfile, "Running " .. name)
			elseif ext == "rb" then
				run_cmd("ruby " .. qfile, "Running " .. name)
			elseif ext == "php" then
				run_cmd("php " .. qfile, "Running " .. name)
			elseif ext == "html" or ext == "htm" then
				run_cmd("open " .. qfile, "Opening " .. name)
			elseif ext == "" or vim.bo.filetype == "oil" or vim.bo.filetype == "netrw" then
				local entries = {
					{ "main.swift", "swift main.swift" },
					{ "main.c", "clang -o " .. out_bin .. " *.c && " .. out_bin },
					{ "main.cpp", "clang++ -std=c++17 -Wno-deprecated-declarations -framework GLUT -framework OpenGL -o " .. out_bin .. " *.cpp && " .. out_bin },
					{ "main.py", "python3 main.py" },
					{ "index.js", "node index.js" },
					{ "index.ts", "bun index.ts" },
				}
				for _, entry in ipairs(entries) do
					if has(entry[1]) then
						run_cmd("cd " .. vim.fn.shellescape(cwd) .. " && " .. entry[2], "Running " .. entry[1])
						return
					end
				end
				vim.notify("No runner configured. CWD: " .. cwd, vim.log.levels.WARN)
			else
				vim.notify("No runner configured. CWD: " .. cwd, vim.log.levels.WARN)
			end
		end

		local function run_project()
			local cwd = vim.fn.getcwd()
			local has = function(f) return vim.fn.filereadable(cwd .. "/" .. f) == 1 end
			vim.cmd("silent wall")

			if has("gradlew") then
				run_cmd("./gradlew run --console=plain", "Gradle run")
			elseif has("pom.xml") then
				run_cmd("mvn -q compile exec:java", "Maven run")
			elseif has("Package.swift") then
				run_cmd("swift run", "Swift Package")
			elseif has("Cargo.toml") then
				run_cmd("cargo run --quiet", "Cargo run")
			elseif has("go.mod") then
				run_cmd("go run .", "Go run")
			elseif has("package.json") then
				local pm = detect_pm(cwd)
				run_cmd(pm .. " run dev || " .. pm .. " start", pm .. " dev")
			elseif has("CMakeLists.txt") then
				run_cmd("cmake --build build && ./build/*", "CMake")
			elseif has("Makefile") then
				run_cmd("make && ./main", "Make")
			else
				run()
			end
		end

		local function stop()
			runner:send("\x03", false)
			vim.defer_fn(function() runner:send("\x03", false) end, 100)
			vim.notify("Stopped", vim.log.levels.INFO)
		end

		local function repeat_last()
			if last_cmd then
				run_cmd(last_cmd, "Repeat")
			else
				vim.notify("Nothing to repeat", vim.log.levels.WARN)
			end
		end

		local function toggle_terminal()
			local was_open = runner:is_open()
			runner:toggle()
			if not was_open then
				vim.defer_fn(focus_runner, 50)
			end
		end

		local function resize_runner(delta)
			if runner:is_open() and runner.window and vim.api.nvim_win_is_valid(runner.window) then
				local h = math.max(5, vim.api.nvim_win_get_height(runner.window) + delta)
				vim.api.nvim_win_set_height(runner.window, h)
			end
		end

		local km = vim.keymap.set
		km({ "n", "t" }, "<F5>", function()
			vim.cmd("stopinsert")
			run()
		end, { desc = "Run file", silent = true })
		km({ "n", "t" }, "<S-F5>", stop, { desc = "Stop runner", silent = true })
		km({ "n", "t" }, "<C-F5>", repeat_last, { desc = "Repeat last run", silent = true })
		km("n", "<F6>", run_project, { desc = "Run project", silent = true })
		km({ "n", "t" }, "<leader>tr", kill_runner, { desc = "Kill/Reset Runner", silent = true })
		km({ "n", "t" }, "<C-Up>", function() resize_runner(2) end, { desc = "Increase Runner Height", silent = true })
		km({ "n", "t" }, "<C-Down>", function() resize_runner(-2) end, { desc = "Decrease Runner Height", silent = true })

		km("n", "<leader>rr", run, { desc = "Run file", silent = true })
		km("n", "<leader>rp", run_project, { desc = "Run project", silent = true })
		km("n", "<leader>rs", stop, { desc = "Stop", silent = true })
		km("n", "<leader>rl", repeat_last, { desc = "Repeat last", silent = true })
		km("n", "<leader>ro", toggle_terminal, { desc = "Toggle output", silent = true })

		km({ "n", "t" }, "<C-`>", toggle_terminal, { desc = "Toggle terminal", silent = true })
		km({ "n", "t" }, "<C-\\>", toggle_terminal, { desc = "Toggle terminal", silent = true })
		km("t", "<Esc><Esc>", "<C-\\><C-n>", { desc = "Exit terminal mode" })
		km("t", "<C-k>", "<C-\\><C-n><C-w>k", { desc = "Go to code above" })

		km("n", "<C-j>", function()
			if runner:is_open() and runner.window and vim.api.nvim_win_is_valid(runner.window)
				and vim.api.nvim_get_current_win() ~= runner.window
			then
				focus_runner()
			else
				vim.cmd.wincmd("j")
			end
		end, { desc = "Focus runner or window down", silent = true })
	end,
}
