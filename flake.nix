{
    inputs = { trip.url = "github:AFnRFCb7/b2cf6681-1053-47b6-9ce8-de4971204a38" ; } ;
    outputs =
        { trip , self } :
            {
                lib =
                    { input ? x : x , output ? x : x } :
                        let
                            base =
                                { pkgs , config , ... } @module :
                                    let
                                        identified = input module ;
                                        in
                                            with identified ;
                                                {
                                                    config.failure =
                                                        {
                                                            outputs =
                                                                {
                                                                    execute =
                                                                        pkgs.writeShellApplication
                                                                            {
                                                                                name = "failure" ;
                                                                                runtimeEnv =
                                                                                    {
                                                                                        EXIT_CODE = builtins.toString config.failure.configuration.exit-code ;
                                                                                        MESSAGE = config.trip.outputs.execute { message = 4117844356328931 ; object = builtins.toJSON config.failure.configuration.message ; } ;
                                                                                    } ;
                                                                                runtimeInputs = [ pkgs.coreutils pkgs.jq ] ;
                                                                                text =
                                                                                    ''
                                                                                        readonly EXIT_CODE MESSAGE
                                                                                        if [[ -t 0 ]]
                                                                                        then
                                                                                            jq --null-input --arg MESSAGE "$MESSAGE" --args --sort-keys '{ "arguments" : $ARGS.positional , "message" : $MESSAGE }' "$@" >&2
                                                                                        else
                                                                                            jq --args --raw-input --argjson MESSAGE "$MESSAGE" --slurp --sort-keys '{ "arguments" : $ARGS.positional , "message" : $MESSAGE , "standard-input" : . }' "$@" >&2
                                                                                        fi
                                                                                        exit "$EXIT_CODE"
                                                                                    '' ;
                                                                            } ;
                                                                } ;
                                                        } ;
                                                    options.failure =
                                                        {
                                                            configuration =
                                                                {
                                                                    exit-code = lib.mkOption { type = lib.types.ints.between 1 255 ; } ;
                                                                    message = lib.mkOption { type = lib.types.anything ; } ;
                                                                } ;
                                                            outputs =
                                                                {
                                                                    execute = lib.mkOption { readOnly = true ; type = lib.types.package ; } ;
                                                                } ;
                                                        } ;
                                                } ;
                            checks =
                                { pkgs , config , ... } @module :
                                    let
                                        identified = input module ;
                                        in
                                            with identified ;
                                                {
                                                    config.failure =
                                                        {
                                                            checks =
                                                                [
                                                                    {
                                                                        check =
                                                                            config.failure.outputs.check
                                                                                {
                                                                                    arguments = [ "6156793772648555" 8289863541557488 ] ;
                                                                                    exit-code = 113 ;
                                                                                    message = 1993861679386289 ;
                                                                                    standard-error = { arguments = [ "6156793772648555" "8289863541557488" ] ; message = 1993861679386289 ; standard-input = "8448571684347679" ; } ;
                                                                                    standard-input = 8448571684347679 ;
                                                                                } ;
                                                                        description =
                                                                            ''
                                                                                if the message is a valid jsonable nix expression the error message will help us pinpoint exactly where things went wrong
                                                                                i recommend that message the contain a unique identifier  - like a unique long integer.
                                                                                when the user encounters a failure containing the identifier the user can grep for that unique random long integer.
                                                                                i also recommend that the message contain all useful jsonable diagnostic data.
                                                                            '' ;
                                                                        enable = true ;
                                                                    }
                                                                ] ;
                                                            outputs =
                                                                {
                                                                    check =
                                                                        { arguments , exit-code , message , standard-error , standard-input } @check-arguments :
                                                                            pkgs.testers.runNixOSTest
                                                                                {
                                                                                    name = "check" ;
                                                                                    nodes.local =
                                                                                        { config , ... } :
                                                                                            {
                                                                                                config.environment.systemPackages =
                                                                                                    [
                                                                                                        (
                                                                                                            pkgs.writeShellApplication
                                                                                                                {
                                                                                                                    name = "execute" ;
                                                                                                                    runtimeEnv =
                                                                                                                        {
                                                                                                                            ARGUMENTS_FILE = builtins.toFile "arguments" ( builtins.toJSON arguments ) ;
                                                                                                                            CHECK_DIRECTORY = "/build/3334782112764148/failure" ;
                                                                                                                            STANDARD_INPUT_FILE =
                                                                                                                                if builtins.typeOf standard-input == "null" then ""
                                                                                                                                else builtins.toFile "standard-input" ( builtins.toJSON standard-input ) ;
                                                                                                                            STANDARD_ERROR_FILE = builtins.toFile "standard-error" ( builtins.toJSON standard-error ) ;
                                                                                                                            STATUS = builtins.toString config.failure.configuration.exit-code ;
                                                                                                                        } ;
                                                                                                                    runtimeInputs = [ config.failure.outputs.execute pkgs.coreutils pkgs.diffutils pkgs.jq ] ;
                                                                                                                    text =
                                                                                                                        ''
                                                                                                                            readonly ARGUMENTS_FILE CHECK_DIRECTORY STANDARD_INPUT_FILE STANDARD_ERROR_FILE STATUS
                                                                                                                            mkdir --parents "$CHECK_DIRECTORY/expected"
                                                                                                                            jq --sort-keys '.' "$STANDARD_ERROR_FILE" > "$CHECK_DIRECTORY/expected/standard-error"
                                                                                                                            touch "$CHECK_DIRECTORY/expected/standard-output"
                                                                                                                            echo "$STATUS" > "$CHECK_DIRECTORY/expected/status"
                                                                                                                            mkdir --parents "$CHECK_DIRECTORY/observed"
                                                                                                                            mapfile -t ARGUMENTS < <( jq --raw-output '.[] | tostring' "$ARGUMENTS_FILE" )
                                                                                                                            readonly ARGUMENTS
                                                                                                                            if [[ -n "$STANDARD_INPUT_FILE" ]]
                                                                                                                            then
                                                                                                                                if failure "${ "$" }{ARGUMENTS[@]}" < "$STANDARD_INPUT_FILE" > "$CHECK_DIRECTORY/observed/standard-output" 2> "$CHECK_DIRECTORY/observed/standard-error"
                                                                                                                                then
                                                                                                                                    echo "$?" > "$CHECK_DIRECTORY/observed/status"
                                                                                                                                else
                                                                                                                                    echo "$?" > "$CHECK_DIRECTORY/observed/status"
                                                                                                                                fi
                                                                                                                            else
                                                                                                                                if failure "${ "$" }{ARGUMENTS[@]}" > "$CHECK_DIRECTORY/observed/standard-output" 2> "$CHECK_DIRECTORY/observed/standard-error"
                                                                                                                                then
                                                                                                                                    echo "$?" > "$CHECK_DIRECTORY/observed/status"
                                                                                                                                else
                                                                                                                                    echo "$?" > "$CHECK_DIRECTORY/observed/status"
                                                                                                                                fi
                                                                                                                            fi
                                                                                                                            diff --recursive --unified "$CHECK_DIRECTORY/expected" "$CHECK_DIRECTORY/observed"
                                                                                                                        '' ;
                                                                                                                }
                                                                                                        )
                                                                                                    ] ;
                                                                                                imports =
                                                                                                    [
                                                                                                        base ( trip.lib { input = input ; output = output ; } )
                                                                                                        (
                                                                                                            { ... } :
                                                                                                                {
                                                                                                                    config.failure.configuration =
                                                                                                                        {
                                                                                                                            exit-code = exit-code ;
                                                                                                                            message = message ;
                                                                                                                        } ;
                                                                                                                }
                                                                                                        )
                                                                                                    ] ;
                                                                                    } ;
                                                                                    testScript =
                                                                                        ''
                                                                                            local.wait_for_unit("multi-user.target")
                                                                                            local.succeed("execute")
                                                                                        '' ;
                                                                                } ;
                                                                } ;
                                                        } ;
                                                    options.failure =
                                                        {
                                                            checks =
                                                                lib.mkOption
                                                                    {
                                                                        type =
                                                                            let
                                                                                type =
                                                                                    lib.types.submodule
                                                                                        {
                                                                                            options =
                                                                                                {
                                                                                                    check = lib.mkOption { type = lib.types.package ; } ;
                                                                                                    description = lib.mkOption { type = lib.types.str ; } ;
                                                                                                    enable = lib.mkOption { type = lib.types.bool ; } ;
                                                                                                } ;
                                                                                        } ;
                                                                                    in lib.types.listOf type ;
                                                                    } ;
                                                            outputs =
                                                                {
                                                                    check = lib.mkOption { readOnly = true ; type = lib.types.functionTo lib.types.package ; } ;
                                                                } ;
                                                        } ;
                                                } ;
                            in output ( { ... } : { imports = [ base checks ] ; } ) ;
            } ;
}