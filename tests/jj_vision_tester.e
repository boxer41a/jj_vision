note
	description: "Root class for testing jj_vision cluster."
	author: "Jimmy J. Johnson"
	date: "21 Apr 06"

class
	JJ_VISION_TESTER

inherit

	JJ_APPLICATION
		redefine
			new_main_window
		end

create
	default_create

feature {NONE} -- Initialization

    new_main_window: TEST_MAIN_WINDOW
            -- A window on a new test record
        local
            r: TEST_RECORD
        do
            create r
            create Result.make (r)
        end

end
