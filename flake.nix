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
                                                                    use =
                                                                        identifier :
                                                                            pkgs.writeShellApplication
                                                                                {
                                                                                    name = "failure" ;
                                                                                    runtimeEnv =
                                                                                        {
                                                                                            EXIT_CODE = builtins.toString config.failure.configuration.exit-code ;
                                                                                            IDENTIFIER = builtins.toJSON identifier ;
                                                                                        } ;
                                                                                    runtimeInputs = [ pkgs.coreutils pkgs.jq ] ;
                                                                                    text =
                                                                                        ''
                                                                                            readonly EXIT_CODE IDENTIFIER
                                                                                            if [[ -t 0 ]]
                                                                                            then
                                                                                                jq --null-input --argjson IDENTIFIER "$IDENTIFIER" --args --sort-keys '{ "arguments" : $ARGS.positional , "identifier" : $IDENTIFIER }' "$@" >&2
                                                                                            else
                                                                                                jq --args --raw-input --argjson IDENTIFIER "$IDENTIFIER" --slurp --sort-keys '{ "arguments" : $ARGS.positional , "identifier" : $IDENTIFIER , "standard-input" : . }' "$@" >&2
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
                                                                    exit-code = lib.mkOption { default = 148 ; type = lib.types.ints.between 1 255 ; } ;
                                                                } ;
                                                            outputs =
                                                                {
                                                                    use = lib.mkOption { readOnly = true ; type = lib.types.functionTo lib.types.package ; } ;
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
                                                                                    identifier = 7686913816728117 ;
                                                                                    standard-error = { arguments = [ "6156793772648555" "8289863541557488" ] ; identifier = 7686913816728117 ; standard-input = "8448571684347679" ; } ;
                                                                                    standard-input = 8448571684347679 ;
                                                                                } ;
                                                                        name = "easy diagnostic" ;
                                                                    }
                                                                    {
                                                                        check =
                                                                            config.failure.outputs.check
                                                                                {
                                                                                    arguments = [ "7261756337342231" 7152776492376269 ] ;
                                                                                    identifier = 7686913816728117 ;
                                                                                    standard-error = { arguments = [ "7261756337342231" "7152776492376269" ] ; identifier = 7686913816728117 ; standard-input = "8448571684347679" ; } ;
                                                                                    standard-input = 8448571684347679 ;
                                                                                } ;
                                                                        name = "difficult diagnostic" ;
                                                                    }
                                                                ] ;
                                                            outputs =
                                                                {
                                                                    check =
                                                                        { arguments , identifier , standard-error , standard-input } @check-arguments :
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
                                                                                                                    runtimeInputs = [ ( config.failure.outputs.use identifier ) pkgs.coreutils pkgs.diffutils pkgs.jq ] ;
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
                                                                                                imports = [ base ( trip.lib { input = input ; output = output ; } ) ] ;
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
                                                                                                    name = lib.mkOption { type = lib.types.str ; } ;
                                                                                                    check = lib.mkOption { type = lib.types.package ; } ;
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