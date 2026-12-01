cmake_minimum_required (VERSION 3.10.0)
project (naett)

set(SRC_DIR ../naett)

set(naett_source "${CMAKE_CURRENT_SOURCE_DIR}/${SRC_DIR}/naett.c")
if(CMAKE_SYSTEM_NAME STREQUAL "Linux")
	# Keep the submodule pristine while adding cancellation to its libcurl backend.
	set(cancel_patch "${CMAKE_CURRENT_SOURCE_DIR}/linux-cancellation.patch")
	set_property(DIRECTORY APPEND PROPERTY CMAKE_CONFIGURE_DEPENDS "${naett_source}" "${cancel_patch}")
	execute_process(COMMAND patch --silent -o "${CMAKE_CURRENT_BINARY_DIR}/naett.c" "${naett_source}" -i "${cancel_patch}"
		RESULT_VARIABLE patch_result)
	if(NOT patch_result EQUAL 0)
		message(FATAL_ERROR "Cannot apply the Naett Linux cancellation patch")
	endif()
	set(naett_source "${CMAKE_CURRENT_BINARY_DIR}/naett.c")
endif()
add_library(naett STATIC "${naett_source}")
target_include_directories(naett PRIVATE "${SRC_DIR}")
if(WIN32)
	target_link_libraries(naett winhttp)
endif()
