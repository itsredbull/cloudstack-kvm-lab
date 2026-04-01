# Bridge Layout Example

Example lab bridge design:

- physical NIC: `enpXsY`
- bridge: `cloudbr0`
- optional guest bridge: `cloudbr1`

Possible layout:

- `cloudbr0` for management/public
- `cloudbr1` for guest traffic

This depends on lab design, zone type, and traffic separation requirements.
