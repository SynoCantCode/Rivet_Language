## rgb
- red: 0 to 255
- green: 0 to 255
- blue: 0 to 255

## rgba
- red: 0 to 255
- green: 0 to 255
- blue: 0 to 255
- alpha: 0 is see-through and 255 is solid

## matrix
- m: 12 numbers that place shapes where 65536 means 1.0

## sized_matrix
- m: 12 numbers that place and size shapes where 65536 means 1.0
- normal_scale: 1 divided by the size so lighting stays right (65536 means 1.0)

## draw
- address: where the shape's records are stored (a multiple of 32)
- count: how many triangles to draw

## triangle
- t: the triangle to draw right now

## put_in_shape
- shape: memory holding your stored shape (a multiple of 32)
- slot: record number inside the shape
- t: the triangle to store there

## sun_lights
- l: the ambient light and 2 suns

## lamps
- l: the 2 lamps

## texture
- slot: texture slot 0 to 255

## shine
- kind: 1 to 3 for a shine slot and 0 for none

## reflect
- kind: 1 to 3 for a reflection and 0 for none

## reflect_setup
- r: the reflection frame and its 3 texture slots and size

## texture_size
- width_log2: 3 to 10 where 8 means 256 wide
- height_log2: 3 to 10 where 8 means 256 tall

## set_texture
- slot: texture slot 0 to 255
- address: where the picture is in memory (a multiple of 32)
- settings: texture_size OR a format OR switches

## load_texture
- slot: texture slot 0 to 255
- name: the file on the card
- where: memory to load it into
- room: how many bytes fit there
- switches: BILINEAR or 0

## load_model
- name: the .TRR or .MDL file
- where: memory to load it into
- room: how many bytes fit there
- first_slot: first texture slot the model may use
- into: the Model that gets filled in

## draw_model
- model: a loaded model which the last matrix places

## background
- color: 0xAARRGGBB that every frame starts as

## near_limit
- distance: closer than this gets cut (65536 means 1.0 and it stays under 2048)

## fog_color
- color: 0xRRGGBB that far things fade toward

## fog_between
- near: clear up to this many units away
- far: full fog from this many units

## fog_row
- row: 0 to 255 where 16 rows doubles the distance
- amount: 0 is clear and 255 is all fog
- next: the following row's amount

## real_lamp_fade
- lamp: 0 or 1

## lamp_row
- lamp: 0 or 1
- row: 0 to 255
- fade: 0 is dark and 255 is full
- next: the following row's fade

## shine_sharpness
- kind: the slot 1 to 3
- sharpness: the curve where 8 is soft and 128 is a hard glint
- strength: brightness 0 to 255

## shine_row
- kind: the slot 1 to 3
- row: 0 to 511 where 511 mirrors the light straight at you
- highlight: this row's value 0 to 255
- next: the following row's value 0 to 255

## shine_strength
- kind: the slot 1 to 3
- strength: brightness 0 to 255

## stats
- into: room for STATS_WORDS ints

