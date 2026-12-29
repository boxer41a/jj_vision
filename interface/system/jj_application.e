note
	description: "[
		Root class for an application built using the "jj_vision" classes
		]"
	date: "19 Jul 03"
	author:		"Jimmy J. Johnson"
	copyright:	"Copyright 2012, Jimmy J. Johnson"
	license:	"Eiffel Forum License v2 (see forum.txt)"
	date:		"$Date: 2015-10-24 07:32:40 -0700 (Sat, 24 Oct 2015) $"
	revision:	"$Revision: 23 $"

class
	JJ_APPLICATION

inherit

	SHARED
		export
			{NONE}
				all
		redefine
			default_create
		end

create
	default_create

feature {NONE} -- Initialization

	frozen default_create
			-- Create the application and run its event loop
		do
			create_application_objects
			create app				-- also pins the GUI to its thread
			application_cell.put (Current)
			initialize_interface
			prepare_application
			app.launch
		end

	create_application_objects
			-- Create retained eiffel objects (i.e. attributes of this class)
			-- This provides a two-step process to appease void safety
		do
		end

	initialize_interface
			-- Build widgets and construct the GUI
			-- For example, this is where to create a main window and show it,
			-- otherwise nothing will show when the application runs.
		do
				-- The window puts itself into the `main_windows' list
			new_main_window.show
		end

	prepare_application
			-- Actions to perform just before the event loop starts
		do
		end

feature -- Access

	new_main_window: JJ_MAIN_WINDOW
			-- Get a new, top-level window
		do
			create Result.make (create {ANY})
		end

feature -- Status report

	is_initialized: BOOLEAN
				-- Is the current application in a usable state?
			do
				Result := not app.is_destroyed
			end

	transport_in_progress: BOOLEAN
			-- Is a pick-and-drop or drag-and-drop under way?
		do
			Result := app.transport_in_progress
		end

feature -- Basic operations

	destroy
			-- End the application
		do
--			save_system_state
			app.destroy
		end

feature {NONE} -- Initialization support

	initialize_directories
			-- Set up the datastores for the system info.
		local
			d: DIRECTORY
		do
			create d.make (Default_data_path.name)
			if not d.exists then
				d.create_dir
			end
			create d.make (Default_settings_path.name)
			if not d.exists then
				d.create_dir
			end
		end

feature -- Access

	application_state: APPLICATION_STATE
			-- The state of the application.
		do
			create Result
		end

feature -- Basic operations

	rebuild_application
			-- Rebuild the windows as they were on the last application exit.
		local
			f: RAW_FILE
			a: ANY
		do
				-- Attempt to read the `application_state' from the disk in order
				-- to begin this execution where the last one left off.
			create f.make (merged_file_name (Default_settings_path.name.as_string_8, "Application_State"))
			if f.exists and then f.is_readable then
				f.open_read
				if f.is_readable then
					if attached {like application_state} f.retrieved as app_state then
							-- Force a call to `widget' causing the creation of new windows.
						a := app_state.view
						is_application_loaded := True
					end
				end
			end
		end

	save_system_state
			-- Save the state of the system for restoration on next execution.
		local
			dn: STRING_32
			fn: STRING
			d: DIRECTORY
			f: RAW_FILE
		do
			dn := Default_settings_path.name
			create d.make (dn)
			if not d.exists then
				d.recursive_create_dir
			end
			fn := merged_file_name (Default_settings_path.name.as_string_8, "Application_State")
--			fn := "Application_state"
			create f.make (fn)
			if f.exists then
				f.wipe_out
--			else	
--				f.create_read_write
			end
			f.create_read_write
			f.general_store (application_state)
			f.close
		end

feature {NONE} -- Implementation

	app: EV_APPLICATION
			-- The Vision2 application used by Current

	is_application_loaded: BOOLEAN
			-- Was the last application state retrieved from a persistent file and
			-- now ready to be used to initialize the application?
			-- Set by `load_application_state'.

	Default_application_state_name: STRING = "Application State"
			-- To be used as file name of file containing the `state'.

end

