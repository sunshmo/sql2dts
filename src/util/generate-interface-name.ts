export function generateInterfaceName(str: string): string {
	const parts = str
		.split('.')
		.flatMap((part) => part.split(/[^A-Za-z0-9]+/))
		.filter(Boolean)
		.map((token) => token.charAt(0).toUpperCase() + token.slice(1));
	const name = parts.join('');
	if (!name) return 'UnknownTable';
	return /^[0-9]/.test(name) ? `_${name}` : name;
}
