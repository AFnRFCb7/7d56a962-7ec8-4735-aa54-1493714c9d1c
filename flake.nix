
{
    inputs = { } ;
    outputs =
        { self } :
            {
                lib =
                    let
                        check =
                            { config , lib , pkgs , ... } :
                                {
                                    config =
                                        {
                                            inputs =
                                                {
                                                    checker =
                                                        {
                                                            check =
                                                                {
                                                                    directory = "/build/check/failure" ;
                                                                    errors =
                                                                        {
                                                                            arguments = 108 ;
                                                                            exact-length = 117 ;
                                                                            key-length = 138 ;
                                                                            key-status = 146 ;
                                                                            standard-error = 157 ;
                                                                            unplanned = 178 ;
                                                                        } ;
                                                                    packages =
                                                                        {
                                                                            coreutils = pkgs.coreutils ;
                                                                            jq = pkgs.jq ;
                                                                        } ;
                                                                    whitelist = [ { inherit ( config.inputs.input ) arguments standard-input ; standard-error = config.inputs.output.standard-error ; } ] ;
                                                                } ;
                                                            errors =
                                                                {
                                                                    object = 199 ;
                                                                    planned = 167 ;
                                                                } ;
                                                            packages =
                                                                {
                                                                    coreutils = pkgs.coreutils ;
                                                                    jq = pkgs.jq ;
                                                                } ;
                                                        } ;
                                                    errors.failure = 182 ;
                                                } ;
                                            output =
                                                pkgs.testers.runNixOSTest
                                                    {
                                                        name = "check" ;
                                                        nodes.local =
                                                            { ... } :
                                                                {
                                                                    config.environment.systemPackages =
                                                                        [
                                                                            (
                                                                                pkgs.writeShellApplication
                                                                                    {
                                                                                        name = "execute" ;
                                                                                        runtimeEnv =
                                                                                            {
                                                                                                ARGUMENTS_JSON_FILE = builtins.toFile "arguments.json" ( builtins.toJSON config.inputs.input.arguments ) ;
                                                                                                DIRECTORY = config.inputs.checker.check.directory ;
                                                                                                FAILURE = builtins.toString config.inputs.errors.failure ;
                                                                                                HAS_STANDARD_INPUT = if config.inputs.input.standard-input == null then "false" else "true" ;
                                                                                                STANDARD_INPUT_FILE = if config.inputs.input.standard-input == null then "" else builtins.toFile "standard-input" config.inputs.input.standard-input ;
                                                                                            } ;
                                                                                        runtimeInputs =
                                                                                            [
                                                                                                pkgs.coreutils
                                                                                                pkgs.jq
                                                                                                (
                                                                                                    let
                                                                                                        eval =
                                                                                                            lib.evalModules
                                                                                                                {
                                                                                                                    specialArgs = { inherit pkgs ; } ;
                                                                                                                    modules = [ checker ( { ... } : { inputs = config.inputs.checker ; } ) ] ;
                                                                                                                } ;
                                                                                                    in eval.config.output
                                                                                                )
                                                                                            ] ;
                                                                                        text =
                                                                                            ''
                                                                                                readonly ARGUMENTS_JSON_FILE DIRECTORY FAILURE HAS_STANDARD_INPUT STANDARD_INPUT_FILE
                                                                                                mapfile -t ARGUMENTS < <( jq --raw-output '.[]' < "$ARGUMENTS_JSON_FILE" )
                                                                                                readonly ARGUMENTS
                                                                                                if [[ "$HAS_STANDARD_INPUT" == true ]] && ! failure "${ "$" }{ARGUMENTS[@]}" < "$STANDARD_INPUT_FILE"
                                                                                                then
                                                                                                    :
                                                                                                elif ! failure "${ "$" }{ARGUMENTS[@]}"
                                                                                                then
                                                                                                    :
                                                                                                else
                                                                                                    jq --null-input --sort-keys --arg STATUS "$?" '{ "status" : $STATUS }' >&2
                                                                                                    FLAG=true
                                                                                                fi
                                                                                                DIAGNOSTIC_FILES=()
                                                                                                while IFS= read -r FILE
                                                                                                do
                                                                                                    DIAGNOSTIC_FILES+=( "$FILE" )
                                                                                                done < <( find "$DIRECTORY/unique" "$DIRECTORY/sequential" -mindepth 2 -maxdepth 2 -type f -name flag.jsonl )
                                                                                                if (( ${ "$" }{#DIAGNOSTIC_FILES[@]} > 0 ))
                                                                                                then
                                                                                                    jq --slurp --sort-keys '.' "${ "$" }{DIAGNOSTIC_FILES[@]}" >&2
                                                                                                    FLAG=true
                                                                                                fi
                                                                                                if [[ -v FLAG ]]
                                                                                                then
                                                                                                    exit "$FAILURE"
                                                                                                fi
                                                                                            '' ;
                                                                                    }
                                                                            )
                                                                        ] ;
                                                                } ;
                                                        testScript =
                                                            ''
                                                                local.wait_for_unit("multi-user.target")
                                                                ${ if config.inputs.mode == true then ''local.succeed("execute")'' else if config.inputs.mode == false then ''local.fail("execute")'' else "" }
                                                            '' ;
                                                    } ;
                                        } ;
                                    key = builtins.hashString "sha512" ( builtins.concatStringsSep "-" [ producer "check" ] ) ;
                                    options =
                                        {
                                            inputs =
                                                {
                                                    checker =
                                                        {
                                                            check =
                                                                lib.mkOption
                                                                    {
                                                                        type =
                                                                            lib.types.submodule
                                                                                {
                                                                                    options =
                                                                                        {
                                                                                            directory = lib.mkOption { readOnly = true ; type = lib.types.str ; } ;
                                                                                            errors =
                                                                                                {
                                                                                                    arguments = lib.mkOption { readOnly = true ; type = lib.types.ints.between 101 110 ; } ;
                                                                                                    exact-length = lib.mkOption { readOnly = true ; type = lib.types.ints.between 111 120 ; } ;
                                                                                                    key-length = lib.mkOption { readOnly = true ; type = lib.types.ints.between 131 140 ; } ;
                                                                                                    key-status = lib.mkOption { readOnly = true ; type = lib.types.ints.between 141 150 ; } ;
                                                                                                    standard-error = lib.mkOption { readOnly = true ; type = lib.types.ints.between 151 160 ; } ;
                                                                                                    unplanned = lib.mkOption { readOnly = true ; type = lib.types.ints.between 171 180 ; } ;
                                                                                                } ;
                                                                                            packages =
                                                                                                {
                                                                                                    coreutils = lib.mkOption { readOnly = true ; type = lib.types.package ; } ;
                                                                                                    jq = lib.mkOption { readOnly = true ; type = lib.types.package ; } ;
                                                                                                } ;
                                                                                            whitelist =
                                                                                                lib.mkOption
                                                                                                    {
                                                                                                        readOnly = true ;
                                                                                                        type =
                                                                                                            let
                                                                                                                type =
                                                                                                                    lib.types.submodule
                                                                                                                        {
                                                                                                                            options =
                                                                                                                                {
                                                                                                                                    arguments = lib.mkOption { type = lib.types.listOf lib.types.str ; } ;
                                                                                                                                    standard-error =
                                                                                                                                        lib.mkOption
                                                                                                                                            {
                                                                                                                                                type =
                                                                                                                                                    lib.types.addCheck
                                                                                                                                                    lib.types.anything
                                                                                                                                                    (
                                                                                                                                                        standard-error :
                                                                                                                                                            let
                                                                                                                                                                eval = builtins.tryEval ( builtins.deepSeq ( builtins.toJSON standard-error ) true ) ;
                                                                                                                                                                in eval.success
                                                                                                                                                    ) ;
                                                                                                                                            } ;
                                                                                                                                    standard-input = lib.mkOption { type = lib.types.nullOr lib.types.str ; } ;
                                                                                                                                } ;
                                                                                                                        } ;
                                                                                                                in
                                                                                                                    lib.types.addCheck
                                                                                                                        ( lib.types.listOf type )
                                                                                                                        (
                                                                                                                            whitelist :
                                                                                                                                builtins.length whitelist ==
                                                                                                                                    builtins.length
                                                                                                                                        (
                                                                                                                                            lib.unique
                                                                                                                                                (
                                                                                                                                                    builtins.map
                                                                                                                                                        (
                                                                                                                                                            invocation :
                                                                                                                                                                {
                                                                                                                                                                    inherit ( invocation ) arguments standard-input ;
                                                                                                                                                                }
                                                                                                                                                        )
                                                                                                                                                        whitelist
                                                                                                                                                )
                                                                                                                                        )
                                                                                                                        ) ;
                                                                                                    } ;
                                                                                        } ;
                                                                                } ;
                                                                    } ;
                                                            errors =
                                                                {
                                                                    object = lib.mkOption { readOnly = true ; type = lib.types.ints.between 191 200 ; } ;
                                                                    planned = lib.mkOption { readOnly = true ; type = lib.types.ints.between 161 170 ; } ;
                                                                } ;
                                                            object =
                                                                lib.mkOption
                                                                    {
                                                                        default = false ;
                                                                        type =
                                                                            lib.types.addCheck
                                                                                lib.types.anything
                                                                                (
                                                                                    object :
                                                                                        let
                                                                                            eval = builtins.tryEval ( builtins.deepSeq ( builtins.toJSON object ) true ) ;
                                                                                            in eval.success
                                                                                ) ;
                                                                    } ;
                                                            packages =
                                                                {
                                                                    coreutils = lib.mkOption { readOnly = true ; type = lib.types.package ; } ;
                                                                    jq = lib.mkOption { readOnly = true ; type = lib.types.package ; } ;
                                                                } ;
                                                        } ;
                                                    errors.failure = lib.mkOption { readOnly = true ; type = lib.types.ints.between 181 190 ; } ;
                                                    input =
                                                        {
                                                            arguments = lib.mkOption { type = lib.types.listOf lib.types.str ; } ;
                                                            standard-input = lib.mkOption { type = lib.types.nullOr lib.types.str ; } ;
                                                        } ;
                                                    mode = lib.mkOption { default = true ; type = lib.types.nullOr lib.types.bool ; } ;
                                                    output.standard-error =
                                                        lib.mkOption
                                                            {
                                                                type =
                                                                    lib.types.addCheck
                                                                    lib.types.anything
                                                                    (
                                                                        standard-error :
                                                                            let
                                                                                eval = builtins.tryEval ( builtins.deepSeq ( builtins.toJSON standard-error ) true ) ;
                                                                                in eval.success
                                                                    ) ;
                                                            } ;
                                                } ;
                                            output = lib.mkOption { readOnly = true ; type = lib.types.package ; } ;
                                        } ;
                                } ;
                        checker =
                            { config , lib , pkgs , ... } :
                                {
                                    config.output =
                                        let
                                            eval =
                                                lib.evalModules
                                                    {
                                                        specialArgs = { inherit pkgs ; } ;
                                                        modules =
                                                            [
                                                                internal
                                                                (
                                                                    { ... } :
                                                                        {
                                                                            config.inputs =
                                                                                {
                                                                                    check =
                                                                                        implementation :
                                                                                            pkgs.writeShellApplication
                                                                                                {
                                                                                                    name = "failure" ;
                                                                                                    runtimeEnv =
                                                                                                        {
                                                                                                            ARGUMENTS_EXIT_CODE = builtins.toString config.inputs.check.errors.arguments ;
                                                                                                            DIRECTORY = config.inputs.check.directory ;
                                                                                                            EXACT_LENGTH_EXIT_CODE = builtins.toString config.inputs.check.errors.exact-length;
                                                                                                            KEY_LENGTH_EXIT_CODE = builtins.toString config.inputs.check.errors.key-length;
                                                                                                            KEY_STATUS_EXIT_CODE = builtins.toString config.inputs.check.errors.key-status;
                                                                                                            STANDARD_ERROR_EXIT_CODE = builtins.toString config.inputs.check.errors.standard-error ;
                                                                                                            UNPLANNED_EXIT_CODE = builtins.toString config.inputs.check.errors.unplanned ;
                                                                                                            WHITELIST_FILE =
                                                                                                                builtins.toFile
                                                                                                                    "whitelist.json"
                                                                                                                        (
                                                                                                                            builtins.toJSON
                                                                                                                                (
                                                                                                                                    builtins.map
                                                                                                                                        (
                                                                                                                                            { arguments , standard-error , standard-input } :
                                                                                                                                                {
                                                                                                                                                    arguments = arguments ;
                                                                                                                                                    has-standard-error = builtins.isString standard-error ;
                                                                                                                                                    has-standard-input = builtins.isString standard-input ;
                                                                                                                                                    has-standard-output = false ;
                                                                                                                                                    standard-error = standard-error ;
                                                                                                                                                    standard-input = if builtins.isString standard-input then standard-input else "" ;
                                                                                                                                                    standard-output = "" ;
                                                                                                                                                    status = config.inputs.errors.planned ;
                                                                                                                                                }
                                                                                                                                        )
                                                                                                                                        config.inputs.check.whitelist
                                                                                                                                )
                                                                                                                        ) ;
                                                                                                        } ;
                                                                                                    runtimeInputs = [ implementation config.inputs.check.packages.coreutils config.inputs.check.packages.jq ] ;
                                                                                                    text =
                                                                                                        ''
                                                                                                            readonly \
                                                                                                                ARGUMENTS_EXIT_CODE \
                                                                                                                DIRECTORY \
                                                                                                                EXACT_LENGTH_EXIT_CODE \
                                                                                                                KEY_LENGTH_EXIT_CODE \
                                                                                                                KEY_STATUS_EXIT_CODE \
                                                                                                                STANDARD_ERROR_EXIT_CODE \
                                                                                                                UNPLANNED_EXIT_CODE \
                                                                                                                WHITELIST_FILE
                                                                                                            mkdir --parents "$DIRECTORY/unique" "$DIRECTORY/sequential"
                                                                                                            INDEX=0
                                                                                                            while ! mkdir "$DIRECTORY/unique/$INDEX" 2> /dev/null
                                                                                                            do
                                                                                                                INDEX=$(( INDEX + 1 ))
                                                                                                            done
                                                                                                            readonly INDEX
                                                                                                            # shellcheck disable=SC2317
                                                                                                            cleanup ( ) {
                                                                                                                EXIT_CODE="$?"
                                                                                                                readonly EXIT_CODE
                                                                                                                if [[ -v MATCHED ]]
                                                                                                                then
                                                                                                                    exit "$EXIT_CODE"
                                                                                                                elif [[ -v STATUS ]]
                                                                                                                then
                                                                                                                    exit "$STATUS"
                                                                                                                else
                                                                                                                    exit "$UNPLANNED_EXIT_CODE"
                                                                                                                fi
                                                                                                            }
                                                                                                            trap cleanup EXIT
                                                                                                            ARGUMENTS_JSON="$( jq --null-input --args --sort-keys '$ARGS.positional' "$@" )" || exit "$ARGUMENTS_EXIT_CODE"
                                                                                                            readonly ARGUMENTS_JSON
                                                                                                            if [[ -t 0 ]]
                                                                                                            then
                                                                                                                HAS_STANDARD_INPUT=false
                                                                                                                touch "$DIRECTORY/unique/$INDEX/standard-input"
                                                                                                                if failure "$@" > "$DIRECTORY/unique/$INDEX/standard-output" 2> "$DIRECTORY/unique/$INDEX/standard-error"
                                                                                                                then
                                                                                                                    STATUS="$?"
                                                                                                                else
                                                                                                                    STATUS="$?"
                                                                                                                fi
                                                                                                            else
                                                                                                                HAS_STANDARD_INPUT=true
                                                                                                                cat > "$DIRECTORY/unique/$INDEX/standard-input"
                                                                                                                if failure "$@" < "$DIRECTORY/unique/$INDEX/standard-input" > "$DIRECTORY/unique/$INDEX/standard-output" 2> "$DIRECTORY/unique/$INDEX/standard-error"
                                                                                                                then
                                                                                                                    STATUS="$?"
                                                                                                                else
                                                                                                                    STATUS="$?"
                                                                                                                fi
                                                                                                            fi
                                                                                                            readonly HAS_STANDARD_INPUT STATUS
                                                                                                            STANDARD_ERROR="$( jq '.' "$DIRECTORY/unique/$INDEX/standard-error" )" || exit "$STANDARD_ERROR_EXIT_CODE"
                                                                                                            jq \
                                                                                                                --sort-keys \
                                                                                                                --argjson ARGUMENTS "$ARGUMENTS_JSON" \
                                                                                                                --argjson HAS_STANDARD_INPUT "$HAS_STANDARD_INPUT" \
                                                                                                                --argjson STANDARD_ERROR "$STANDARD_ERROR" \
                                                                                                                --rawfile STANDARD_INPUT "$DIRECTORY/unique/$INDEX/standard-input" \
                                                                                                                --argjson STATUS "$STATUS" \
                                                                                                                '
                                                                                                                    {
                                                                                                                        "exact" :
                                                                                                                            map
                                                                                                                                (
                                                                                                                                    select
                                                                                                                                        (
                                                                                                                                            .arguments == $ARGUMENTS
                                                                                                                                            and
                                                                                                                                            .["has-standard-input"] == $HAS_STANDARD_INPUT
                                                                                                                                            and
                                                                                                                                            .["standard-input"] == $STANDARD_INPUT
                                                                                                                                            and
                                                                                                                                            .["standard-error"] == $STANDARD_ERROR
                                                                                                                                        )
                                                                                                                                ) ,
                                                                                                                        "key" :
                                                                                                                            map
                                                                                                                                (
                                                                                                                                    select
                                                                                                                                        (
                                                                                                                                            .arguments == $ARGUMENTS
                                                                                                                                            and
                                                                                                                                            .["has-standard-input"] == $HAS_STANDARD_INPUT
                                                                                                                                            and
                                                                                                                                            .["standard-input"] == $STANDARD_INPUT
                                                                                                                                        )
                                                                                                                                )
                                                                                                                    }
                                                                                                                ' "$WHITELIST_FILE" > "$DIRECTORY/unique/$INDEX/matches.json"
                                                                                                            EXACT_LENGTH="$( jq '.exact | length' "$DIRECTORY/unique/$INDEX/matches.json" )" || exit "$EXACT_LENGTH_EXIT_CODE"
                                                                                                            KEY_LENGTH="$( jq '.key | length' "$DIRECTORY/unique/$INDEX/matches.json" )" || exit "$KEY_LENGTH_EXIT_CODE"
                                                                                                            if [[ "$EXACT_LENGTH" == 1 ]]
                                                                                                            then
                                                                                                                MATCHED=true
                                                                                                                readonly MATCHED
                                                                                                                jq --join-output --raw-output '.exact[0]["standard-output"]' "$DIRECTORY/unique/$INDEX/matches.json"
                                                                                                                jq --join-output --raw-output '.exact[0]["standard-error"]' "$DIRECTORY/unique/$INDEX/matches.json" >&2
                                                                                                                exit "$STATUS"
                                                                                                            elif [[ "$KEY_LENGTH" == 1 ]]
                                                                                                            then
                                                                                                                MATCHED=true
                                                                                                                readonly MATCHED
                                                                                                                jq --arg MESSAGE "we found 1 key match but no exact matches" '{ "message" : $MESSAGE , "matches" : . }' "$DIRECTORY/unique/$INDEX/matches.json" >> "$DIRECTORY/unique/$INDEX/flag.jsonl"
                                                                                                                jq --join-output --raw-output '.key[0]["standard-output"]' "$DIRECTORY/unique/$INDEX/matches.json"
                                                                                                                jq --join-output --raw-output '.key[0]["standard-error"]' "$DIRECTORY/unique/$INDEX/matches.json" >&2
                                                                                                                KEY_STATUS="$( jq --raw-output '.key[0].status' "$DIRECTORY/unique/$INDEX/matches.json" )" || exit "$KEY_STATUS_EXIT_CODE"
                                                                                                                exit "$KEY_STATUS"
                                                                                                            else
                                                                                                                MATCHED=true
                                                                                                                readonly MATCHED
                                                                                                                jq --arg MESSAGE "we found no key matches" '{ "message" : $MESSAGE , "matches" : . }' "$DIRECTORY/unique/$INDEX/matches.json" >> "$DIRECTORY/unique/$INDEX/flag.jsonl"
                                                                                                                cat "$DIRECTORY/unique/$INDEX/standard-output"
                                                                                                                cat "$DIRECTORY/unique/$INDEX/standard-error" >&2
                                                                                                                exit "$STATUS"
                                                                                                            fi
                                                                                                        '' ;
                                                                                                } ;
                                                                                    errors = config.inputs.errors ;
                                                                                    object = config.inputs.object ;
                                                                                    packages = config.inputs.packages ;
                                                                                } ;
                                                                        }
                                                                )
                                                            ] ;
                                                    } ;
                                            in eval.config.output ;
                                    key = builtins.hashString "sha512" ( builtins.concatStringsSep "-" [ producer "checker" ] ) ;
                                    options =
                                        {
                                            inputs =
                                                {
                                                    check =
                                                        lib.mkOption
                                                            {
                                                                type =
                                                                    lib.types.submodule
                                                                        {
                                                                            options =
                                                                                {
                                                                                    directory = lib.mkOption { default = "/build/checker/failure" ; type = lib.types.str ; } ;
                                                                                    errors =
                                                                                        {
                                                                                            arguments = lib.mkOption { default = 103 ; type = lib.types.ints.between 101 110 ; } ;
                                                                                            exact-length = lib.mkOption { default = 113 ; type = lib.types.ints.between 111 120 ; } ;
                                                                                            key-length = lib.mkOption { default = 133 ; type = lib.types.ints.between 131 140 ; } ;
                                                                                            key-status = lib.mkOption { default = 143 ; type = lib.types.ints.between 141 150 ; } ;
                                                                                            standard-error = lib.mkOption { default = 153 ; type = lib.types.ints.between 151 160 ; } ;
                                                                                            unplanned = lib.mkOption { default = 173 ; type = lib.types.ints.between 171 180 ; } ;
                                                                                        } ;
                                                                                    packages =
                                                                                        {
                                                                                            coreutils = lib.mkOption { default = pkgs.coreutils ; type = lib.types.package ; } ;
                                                                                            jq = lib.mkOption { default = pkgs.jq ; type = lib.types.package ; } ;
                                                                                        } ;
                                                                                    whitelist =
                                                                                        lib.mkOption
                                                                                            {
                                                                                                type =
                                                                                                    let
                                                                                                        type =
                                                                                                            lib.types.submodule
                                                                                                                {
                                                                                                                    options =
                                                                                                                        {
                                                                                                                            arguments = lib.mkOption { type = lib.types.listOf lib.types.str ; } ;
                                                                                                                            standard-error =
                                                                                                                                lib.mkOption
                                                                                                                                    {
                                                                                                                                        type =
                                                                                                                                            lib.types.addCheck
                                                                                                                                            lib.types.anything
                                                                                                                                            (
                                                                                                                                                standard-error :
                                                                                                                                                    let
                                                                                                                                                        eval = builtins.tryEval ( builtins.deepSeq ( builtins.toJSON standard-error ) true ) ;
                                                                                                                                                        in eval.success
                                                                                                                                            ) ;
                                                                                                                                    } ;
                                                                                                                            standard-input = lib.mkOption { type = lib.types.nullOr lib.types.str ; } ;
                                                                                                                        } ;
                                                                                                                } ;
                                                                                                        in
                                                                                                            lib.types.addCheck
                                                                                                                ( lib.types.listOf type )
                                                                                                                (
                                                                                                                    whitelist :
                                                                                                                        builtins.length whitelist ==
                                                                                                                            builtins.length
                                                                                                                                (
                                                                                                                                    lib.unique
                                                                                                                                        (
                                                                                                                                            builtins.map
                                                                                                                                                (
                                                                                                                                                    invocation :
                                                                                                                                                        {
                                                                                                                                                            inherit ( invocation ) arguments standard-input ;
                                                                                                                                                        }
                                                                                                                                                )
                                                                                                                                                whitelist
                                                                                                                                        )
                                                                                                                                )
                                                                                                                ) ;
                                                                                            } ;
                                                                                } ;
                                                                        } ;
                                                            } ;
                                                    errors =
                                                        {
                                                            object = lib.mkOption { default = 194 ; type = lib.types.ints.between 191 200 ; } ;
                                                            planned = lib.mkOption { default = 162 ; type = lib.types.ints.between 161 170 ; } ;
                                                        } ;
                                                    object =
                                                        lib.mkOption
                                                            {
                                                                default = false ;
                                                                type =
                                                                    lib.types.addCheck
                                                                        lib.types.anything
                                                                        (
                                                                            object :
                                                                                let
                                                                                    eval = builtins.tryEval ( builtins.deepSeq ( builtins.toJSON object ) true ) ;
                                                                                    in eval.success
                                                                        ) ;
                                                            } ;
                                                    packages =
                                                        {
                                                            coreutils = lib.mkOption { default = pkgs.coreutils ; type = lib.types.package ; } ;
                                                            jq = lib.mkOption { default = pkgs.jq ; type = lib.types.package ; } ;
                                                        } ;
                                                } ;
                                            output = lib.mkOption { readOnly = true ; type = lib.types.package ; } ;
                                        } ;
                                } ;
                        checks =
                            { lib , pkgs , ... } :
                                {
                                    config.output =
                                        [
                                            {
                                                check =
                                                    let
                                                        eval =
                                                            lib.evalModules
                                                                {
                                                                    specialArgs = { inherit pkgs ; } ;
                                                                    modules =
                                                                        [
                                                                            check
                                                                            (
                                                                                { ... } :
                                                                                    {
                                                                                        config.inputs =
                                                                                            {
                                                                                                checker.object = 4197686983823383 ;
                                                                                                input =
                                                                                                    {
                                                                                                        arguments = [ "2414547739794287" "1471268797685419" ] ;
                                                                                                        standard-input = "1944477394464994" ;
                                                                                                    } ;
                                                                                                mode = true ;
                                                                                                output.standard-error = { arguments = [ "2414547739794287" "1471268797685419" ] ; object = 4197686983823383 ; standard-input = "1944477394464994" ; } ;
                                                                                            } ;
                                                                                    }
                                                                            )
                                                                        ] ;
                                                                } ;
                                                        in eval.config.output ;
                                                description =
                                                    ''
                                                        with standard input
                                                    '' ;
                                            }
                                            {
                                                check =
                                                    let
                                                        eval =
                                                            lib.evalModules
                                                                {
                                                                    specialArgs = { inherit pkgs ; } ;
                                                                    modules =
                                                                        [
                                                                            check
                                                                            (
                                                                                { ... } :
                                                                                    {
                                                                                        config.inputs =
                                                                                            {
                                                                                                checker.object = 3264674879917527 ;
                                                                                                input =
                                                                                                    {
                                                                                                        arguments = [ "6541338239164389" "6248147861196952" ] ;
                                                                                                        standard-input = null ;
                                                                                                    } ;
                                                                                                mode = true ;
                                                                                                output.standard-error = { arguments = [ "6541338239164389" "6248147861196952" ] ; object = 3264674879917527 ; } ;
                                                                                            } ;
                                                                                    }
                                                                            )
                                                                        ] ;
                                                                } ;
                                                        in eval.config.output ;
                                                description =
                                                    ''
                                                        without standard input
                                                    '' ;
                                            }
                                            {
                                                check =
                                                    let
                                                        eval =
                                                            lib.evalModules
                                                                {
                                                                    specialArgs = { inherit pkgs ; } ;
                                                                    modules =
                                                                        [
                                                                            check
                                                                            (
                                                                                { ... } :
                                                                                    {
                                                                                        config.inputs =
                                                                                            {
                                                                                                checker.object = 9893553273921619 ;
                                                                                                input =
                                                                                                    {
                                                                                                        arguments = [ "7635925473192647" "1581886561782891" ] ;
                                                                                                        standard-input = "8622447986992929" ;
                                                                                                    } ;
                                                                                                mode = false ;
                                                                                                output.standard-error = { arguments = [ "5216284846931137" "7223376629928364" ] ; object = 9893553273921619 ; } ;
                                                                                             } ;
                                                                                    }
                                                                            )
                                                                        ] ;
                                                                } ;
                                                        in eval.config.output ;
                                                description =
                                                    ''
                                                        Verify that execution fails when the observed arguments,
                                                        standard-error, and standard-input do not match the expected
                                                        invocation.

                                                        We give the test standard input.
                                                        it expects no standard input.

                                                        Enabling this test enables one to
                                                        1. verify that the checks actually do stuff
                                                        2. see what is supposed to be generated
                                                    '' ;
                                            }
                                            {
                                                check =
                                                    let
                                                        eval =
                                                            lib.evalModules
                                                                {
                                                                    specialArgs = { inherit pkgs ; } ;
                                                                    modules =
                                                                        [
                                                                            check
                                                                            (
                                                                                { ... } :
                                                                                    {
                                                                                        config.inputs =
                                                                                            {
                                                                                                checker.object = 1813634653338586 ;
                                                                                                input =
                                                                                                    {
                                                                                                        arguments = [ "6715217338915877" "6625568541898981" ] ;
                                                                                                        standard-input = null ;
                                                                                                    } ;
                                                                                                mode = false ;
                                                                                                output.standard-error = { arguments = [ "8224687523435132" "6482614695292339" ] ; object = 1813634653338586 ; standard-input = "7983639688771259" ; } ;
                                                                                            } ;
                                                                                    }
                                                                            )
                                                                        ] ;
                                                                } ;
                                                        in eval.config.output ;
                                                description =
                                                    ''
                                                        Verify that execution fails when the observed arguments,
                                                        standard-error, and standard-input do not match the expected
                                                        invocation.

                                                        We do not give the test standard input.
                                                        it expects standard input.

                                                        Enabling this test enables one to
                                                        1. verify that the checks actually do stuff
                                                        2. see what is supposed to be generated
                                                    '' ;
                                            }
                                            {
                                                check =
                                                    let
                                                        eval =
                                                            lib.evalModules
                                                                {
                                                                    specialArgs = { inherit pkgs ; } ;
                                                                    modules =
                                                                        [
                                                                            check
                                                                            (
                                                                                { ... } :
                                                                                    {
                                                                                        config.inputs =
                                                                                            {
                                                                                                checker.object = 9268325641247471 ;
                                                                                                input =
                                                                                                    {
                                                                                                        arguments = [ "3268182464231623" "7235655536541688" ] ;
                                                                                                        standard-input = "5459936714974857" ;
                                                                                                    } ;
                                                                                                mode = false ;
                                                                                                output.standard-error = { arguments = [ "7769365162772387" "1132583834751227" ] ; object = 9268325641247471 ; standard-input = "2437774715659432" ; } ;
                                                                                            } ;
                                                                                    }
                                                                            )
                                                                        ] ;
                                                                } ;
                                                        in eval.config.output ;
                                                description =
                                                    ''
                                                        Verify that execution fails when the observed arguments,
                                                        standard-error, and standard-input do not match the expected
                                                        invocation.

                                                        We give the test standard input.
                                                        it expects no standard input.

                                                        Enabling this test enables one to
                                                        1. verify that the checks actually do stuff
                                                        2. see what is supposed to be generated
                                                    '' ;
                                            }
                                        ] ;
                                    key = builtins.hashString "sha512" ( builtins.concatStringsSep "-" [ producer "checks" ] ) ;
                                    options =
                                        {
                                            output =
                                                lib.mkOption
                                                    {
                                                        readOnly = true ;
                                                        type =
                                                            let
                                                                type =
                                                                    lib.types.submodule
                                                                        {
                                                                            options =
                                                                                {
                                                                                    check = lib.mkOption { type = lib.types.package ; } ;
                                                                                    description = lib.mkOption { type = lib.types.str ; } ;
                                                                                } ;
                                                                        } ;
                                                                in lib.types.listOf type ;
                                                    } ;
                                        } ;
                                } ;
                        internal =
                            { config , lib , pkgs , ... } :
                                {
                                    config.output =
                                        let
                                            implementation =
                                                pkgs.writeShellApplication
                                                    {
                                                        name = "failure" ;
                                                        runtimeEnv =
                                                            {
                                                                OBJECT_EXIT_CODE = builtins.toString config.inputs.errors.object ;
                                                                OBJECT_FILE = builtins.toFile "object.json" ( builtins.toJSON config.inputs.object ) ;
                                                                PLANNED_EXIT_CODE = builtins.toString config.inputs.errors.planned ;
                                                            } ;
                                                        runtimeInputs = [ config.inputs.packages.coreutils config.inputs.packages.jq ] ;
                                                        text =
                                                            ''
                                                                readonly OBJECT_FILE PLANNED_EXIT_CODE
                                                                OBJECT="$( jq '.' "$OBJECT_FILE" )" || exit "$OBJECT_EXIT_CODE"
                                                                readonly OBJECT
                                                                if [[ -t 0 ]]
                                                                then
                                                                    jq --null-input --argjson OBJECT "$OBJECT" --args --sort-keys '{ "arguments" : $ARGS.positional , "object" : $OBJECT }' "$@" >&2
                                                                else
                                                                    jq --args --raw-input --slurp --argjson OBJECT "$OBJECT" --sort-keys '{ "arguments" : $ARGS.positional , "object" : $OBJECT , "standard-input" : . }' "$@" >&2
                                                                fi
                                                                exit "$PLANNED_EXIT_CODE"
                                                            '' ;
                                                    } ;
                                            in if config.inputs.check == null then implementation else config.inputs.check implementation ;
                                    key = builtins.hashString "sha512" ( builtins.concatStringsSep "-" [ producer "internal" ] ) ;
                                    options =
                                        {
                                            inputs =
                                                {
                                                    check = lib.mkOption { type = lib.types.nullOr ( lib.types.functionTo lib.types.package ) ; } ;
                                                    errors =
                                                        {
                                                            object = lib.mkOption { type = lib.types.ints.between 191 200 ; } ;
                                                            planned = lib.mkOption { type = lib.types.ints.between 161 170 ; } ;
                                                        } ;
                                                    object =
                                                        lib.mkOption
                                                            {
                                                                type =
                                                                    lib.types.addCheck
                                                                        lib.types.anything
                                                                        (
                                                                            object :
                                                                                let
                                                                                    eval = builtins.tryEval ( builtins.deepSeq ( builtins.toJSON object ) true ) ;
                                                                                    in eval.success
                                                                        ) ;
                                                            } ;
                                                    packages =
                                                        {
                                                            coreutils = lib.mkOption { type = lib.types.package ; } ;
                                                            jq = lib.mkOption { type = lib.types.package ; } ;
                                                        } ;
                                                } ;
                                            output = lib.mkOption { readOnly = true ; type = lib.types.package ; } ;
                                        } ;
                                } ;
                        user =
                            { config , lib , pkgs , ... } :
                                {
                                    config.output =
                                        let
                                            eval =
                                                lib.evalModules
                                                    {
                                                        specialArgs = { inherit pkgs ; } ;
                                                        modules =
                                                            [
                                                                internal
                                                                (
                                                                    { ... } :
                                                                        {
                                                                            config.inputs =
                                                                                {
                                                                                    check = null ;
                                                                                    errors = config.inputs.errors ;
                                                                                    object = config.inputs.object ;
                                                                                    packages = config.inputs.packages ;
                                                                                } ;
                                                                        }
                                                                )
                                                            ] ;
                                                    } ;
                                            in eval.config.output ;
                                    key = builtins.hashString "sha512" ( builtins.concatStringsSep "-" [ producer "user" ] ) ;
                                    options =
                                        {
                                            inputs =
                                                {
                                                    errors =
                                                        {
                                                            object = lib.mkOption { default = 197 ; type = lib.types.ints.between 191 200 ; } ;
                                                            planned = lib.mkOption { default = 164 ; type = lib.types.ints.between 161 170 ; } ;
                                                        } ;
                                                    object =
                                                        lib.mkOption
                                                            {
                                                                default = true ;
                                                                type =
                                                                    lib.types.addCheck
                                                                        lib.types.anything
                                                                        (
                                                                            object :
                                                                                let
                                                                                    eval = builtins.tryEval ( builtins.deepSeq ( builtins.toJSON object ) true ) ;
                                                                                    in eval.success
                                                                        ) ;
                                                            } ;
                                                    packages =
                                                        {
                                                            coreutils = lib.mkOption { default = pkgs.coreutils ; type = lib.types.package ; } ;
                                                            jq = lib.mkOption { default = pkgs.jq ; type = lib.types.package ; } ;
                                                        } ;
                                                } ;
                                            output = lib.mkOption { readOnly = true ; type = lib.types.package ; } ;
                                        } ;
                                } ;
                        producer = "4282913718834538" ;
                        in { inherit check checker checks user ; } ;
            } ;
}
